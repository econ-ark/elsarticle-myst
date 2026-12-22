#!/usr/bin/env bash
# Check the TEXT, metadata and fonts of every sample PDF.
#
#   scripts/check-content.sh              check the PDFs in example/exports
#   scripts/check-content.sh --diff       show how their text differs from the
#                                         PDFs of the last commit
#   scripts/check-content.sh --self-test  rejection test: seed defects and
#                                         confirm each one is caught
#
# The other gates test whether the build SUCCEEDED. This one tests what it
# PRODUCED. After a change to the template or the sample, read --diff before
# committing: two builds of the same source extract to the same text.

set -uo pipefail

# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
EXPORTS="$ROOT/example/exports"

PDFS=(
  sample-sc
  sample-dc
  sample-sc-numbers
  sample-long
  sample-elsarticle
  sample-elsarticle-5p
)

# Anchors every sample must contain, so that an empty or truncated PDF fails.
ANCHORS=(
  'Supplementary Methods'
  'Mittelbach'
  'References'
  'William Shakespeare'
)
MIN_LINES=400

extract() { pdftotext "$1" - 2>/dev/null; }

# Positive control: the absence checks below would pass on an empty PDF.
check_substance() {
  local name=$1 text=$2 lines a
  lines=$(wc -l <<<"$text")
  if [ "$lines" -lt "$MIN_LINES" ]; then
    bad "$name: only $lines lines of text; expected at least $MIN_LINES"
    return
  fi
  for a in "${ANCHORS[@]}"; do
    if ! grep -qF -- "$a" <<<"$text"; then
      bad "$name: anchor missing from the extracted text: $a"
      return
    fi
  done
  ok "$name: substantive ($lines lines, every anchor present)"
}

# elsarticle's \title drops its title-note mark after its FIRST printing. Passes when
# the graphical-abstract and highlights pages are free of marks and a title-page
# line has one mid-line (a footnote line STARTS with it). Pages split on form feeds.
check_title_marks() {
  local name=$1 text=$2 counts prelim inline
  counts=$(awk 'BEGIN { RS = "\f" }
    { n = split($0, L, "\n"); f = ""
      for (i = 1; i <= n; i++) if (L[i] != "") { f = L[i]; break }
      if (f == "Graphical Abstract" || f == "Highlights") { pm += gsub(/⋆/, "&") }
      else if (!done) { for (i = 1; i <= n; i++) if (L[i] ~ /⋆/ && L[i] !~ /^⋆/) ti++; done = 1 } }
    END { print pm + 0, ti + 0 }' <<<"$text")
  read -r prelim inline <<<"$counts"
  if [ "$prelim" -gt 0 ]; then
    bad "$name: a title-note mark printed on a graphical-abstract or highlights page"
  elif [ "$inline" -lt 1 ]; then
    bad "$name: the title page's title lost its title-note mark"
  else
    ok "$name: the title-note mark is on the title page only"
  fi
}

# A STIX font means CAS loaded the pdfLaTeX-only stix package under XeLaTeX,
# which garbles math (minus as *, \in as E-umlaut). $2 lists the PDF's fonts.
check_fonts() {
  local name=$1 fonts=$2
  if [ -z "$fonts" ]; then
    bad "$name: pdffonts lists no fonts; the STIX check is vacuous"
  elif grep -qi stix <<<"$fonts"; then
    bad "$name: embeds STIX fonts; stix was loaded under XeLaTeX and garbles math"
  else
    ok "$name: no STIX fonts"
  fi
}

# PDF metadata against the sample's own frontmatter. Title is "title: subtitle",
# Author the names joined ", ", and empty for an export with `blind: double`.
# CAS once titled every PDF by its subtitle and wrote U+2C20 after the names.
fm() { yq --front-matter=extract -r "$1" "$ROOT/example/sample-article.md"; }
want_title() { local sub; sub=$(fm '.subtitle // ""'); printf '%s\n' "$(fm '.title')${sub:+: $sub}"; }
want_names() { fm '[.authors[].name] | join(", ")'; }
is_double_blind() { [ "$(fm ".exports[] | select(.output == \"exports/$1.pdf\") | .blind // \"\"")" = double ]; }
check_metadata() {
  local name=$1 title=$2 author=$3 want_title want_author
  want_title=$(want_title); want_author=$(want_names)
  [ -n "$want_author" ] || { bad "$name: the sample names no authors; the metadata check is vacuous"; return; }
  if is_double_blind "$name"; then want_author=''; fi
  if [ "$title" != "$want_title" ]; then
    bad "$name: PDF Title is '$title', expected '$want_title'"
  elif [ "$author" != "$want_author" ]; then
    bad "$name: PDF Author is '$author', expected '$want_author'"
  elif [ -z "$want_author" ]; then
    ok "$name: PDF Title matches the frontmatter, and no author is named (double-blind)"
  else
    ok "$name: PDF Title and Author match the frontmatter"
  fi
}

# A literal '??' is an unresolved cross-reference, and two ways it arises raise
# NO LaTeX warning, so the compile-log gate cannot see them. See README.md
# "Known upstream limitations".
check_no_unresolved_refs() {
  local name=$1 text=$2 hit
  hit=$(grep -n '??' <<<"$text" | head -3)
  if [ -n "$hit" ]; then
    bad "$name: unresolved cross-reference(s) in the PDF text"
    printf '      %s\n' "$hit"
  else
    ok "$name: no unresolved cross-references"
  fi
}

# An appendix that lost its letter prints "A.1" as ".1" and "Table B.5" as
# "Table .5". Neither raises a LaTeX message.
check_numbering() {
  local name=$1 hit
  hit=$(grep -nE '^\.[0-9]|(Table|Figure|Section|Appendix) \.[0-9]' <<<"$2" | head -3)
  if [ -n "$hit" ]; then
    bad "$name: a heading or float number lost its appendix letter"
    printf '      %s\n' "$hit"
  else
    ok "$name: every appendix number has its letter"
  fi
}

check_one() {
  local name=$1 pdf="$EXPORTS/$1.pdf" text info
  if [ ! -s "$pdf" ]; then
    bad "$name: $pdf is missing or empty"
    return
  fi
  text=$(extract "$pdf")
  check_substance "$name" "$text"
  check_no_unresolved_refs "$name" "$text"
  check_numbering "$name" "$text"
  info=$(pdfinfo "$pdf" 2>/dev/null)
  check_metadata "$name" "$(sed -n 's/^Title: *//p' <<<"$info")" "$(sed -n 's/^Author: *//p' <<<"$info")"
  check_fonts "$name" "$(pdffonts "$pdf" 2>/dev/null | awk 'NR > 2 { print $1 }')"
  # A double-blind export prints no title-note marks at all.
  is_double_blind "$name" || check_title_marks "$name" "$text"
}

# The checks above read only the PDFs that PDFS lists.
check_closure() {
  local f base
  for f in "$EXPORTS"/*.pdf; do
    base=$(basename "$f" .pdf)
    [[ " ${PDFS[*]} " == *" $base "* ]] || bad "closure: $base.pdf is not in PDFS, so nothing checks it"
  done
}

# Text of PDF $2 against PDF $3, labeled $1.
diff_text() {
  diff -u --label "$1 (last commit)" --label "$1 (now)" <(extract "$2") <(extract "$3") \
    && ok "$1: same text as in the last commit"
}

do_diff() {
  local n old
  require_pdftotext || return 1
  old=$(mktemp)
  for n in "${PDFS[@]}"; do
    if git -C "$ROOT" show "HEAD:example/exports/$n.pdf" > "$old" 2>/dev/null; then
      diff_text "$n" "$old" "$EXPORTS/$n.pdf"
    else
      echo "new   $n: not in the last commit"
    fi
  done
  rm -f "$old"
}

do_check() {
  local n
  require_pdftotext || return 1
  for n in "${PDFS[@]}"; do check_one "$n"; done
  check_closure
  verdict "$fail" 'every sample PDF has its content, metadata and fonts.' 'see above.'
}

# Rejection test. Each seeded defect targets ONE assertion; a checker whose
# assertions are never individually exercised proves only that it can print ok.
do_self_test() {
  local rc=0 tmp out
  expect_fail() {
    local label=$1 pattern=$2
    shift 2
    tmp=$(mktemp -d)
    mkdir -p "$tmp/example/exports" "$tmp/scripts"
    cp "$EXPORTS"/*.pdf "$tmp/example/exports/" 2>/dev/null
    cp "$ROOT/example/sample-article.md" "$tmp/example/"
    cp "$ROOT/scripts/check-content.sh" "$ROOT/scripts/lib.sh" "$tmp/scripts/"
    ( cd "$tmp" && "$@" )
    out=$(ROOT="$tmp" bash "$tmp/scripts/check-content.sh" 2>&1)
    expect_caught "$label" "^FAIL  $pattern" "$out"
    rm -rf "$tmp"
  }

  # The size guard misses a truncated PDF: the file is not empty, and pdftotext
  # finds no text in it.
  expect_fail "truncated PDF yielding no text" "sample-sc-numbers: only" \
    bash -c 'head -c 3000 example/exports/sample-sc-numbers.pdf > t && mv t example/exports/sample-sc-numbers.pdf'
  # The ?? check is exercised at FUNCTION level: seeding it through a real PDF
  # would need a PDF writer in CI, and rebuilding a sample with a broken ref is
  # far slower than feeding the extracted text directly.
  out=$( fail=0; check_no_unresolved_refs probe "Cross-ref: Sec ?? and Algorithm ??." )
  expect_caught 'an unresolved cross-reference' '^FAIL  probe: unresolved cross-reference' "$out"
  out=$( fail=0; check_no_unresolved_refs probe "Ordinary prose with no markers." )
  expect_passes 'clean text through the ?? check' '^ok    probe: no unresolved' "$out"
  out=$( fail=0; check_substance probe "$(printf 'line\n%.0s' $(seq "$MIN_LINES"))" )
  expect_caught 'a long text without its anchors' '^FAIL  probe: anchor missing' "$out"
  out=$( fail=0; check_numbering probe $'.1. Supplementary Methods\nTable .5' )
  expect_caught 'appendix numbers without their letter' '^FAIL  probe: a heading or float number' "$out"
  out=$( diff_text probe "$EXPORTS/sample-sc.pdf" "$EXPORTS/sample-dc.pdf" )
  expect_caught 'a text change in --diff' '^+++ probe (now)' "$out"
  out=$( diff_text probe "$EXPORTS/sample-sc.pdf" "$EXPORTS/sample-sc.pdf" )
  expect_passes 'the same PDF twice through --diff' '^ok    probe: same text' "$out"
  # Title-note marks, at function level for the same reason as the ?? check.
  # The first text is the defect: mark stolen by the graphical-abstract page.
  local stolen=$'Graphical Abstract\nTitle⋆,⋆⋆\n\fHighlights\nTitle\n\fTitle\nA. Author\n⋆ Funded.'
  local placed=$'Graphical Abstract\nTitle\n\fHighlights\nTitle\n\fTitle⋆,⋆⋆\nA. Author\n⋆ Funded.'
  out=$( fail=0; check_title_marks probe "$stolen" )
  expect_caught 'a title-note mark stolen by the graphical-abstract page' '^FAIL  probe: a title-note mark printed' "$out"
  out=$( fail=0; check_title_marks probe "$placed" )
  expect_passes 'a mark on the title page alone' '^ok    probe: the title-note mark is on the title page only' "$out"
  # Fonts, at function level: one seed for stix loaded under XeLaTeX, one for an
  # empty font list.
  out=$( fail=0; check_fonts probe $'CQVJVE+LMRoman10-Regular-Identity-H\nMTQNLZ+STIXMath-Italic' )
  expect_caught 'a STIX font in a CAS PDF' '^FAIL  probe: embeds STIX fonts' "$out"
  out=$( fail=0; check_fonts probe '' )
  expect_caught 'an empty font list' '^FAIL  probe: pdffonts lists no fonts' "$out"
  # Metadata, at function level: CAS's U+2C20 after the names, the subtitle as
  # Title, and authors named in the double-blind export.
  local ftitle names
  ftitle=$(want_title); names=$(want_names)
  out=$( fail=0; check_metadata sample-sc "$ftitle" "$names"$'Ⱐ' )
  expect_caught 'U+2C20 after the PDF author names' '^FAIL  sample-sc: PDF Author' "$out"
  out=$( fail=0; check_metadata sample-sc "$(fm '.subtitle')" "$names" )
  expect_caught 'the subtitle as PDF Title' '^FAIL  sample-sc: PDF Title' "$out"
  out=$( fail=0; check_metadata sample-elsarticle-5p "$ftitle" "$names" )
  expect_caught 'authors named in the double-blind PDF metadata' '^FAIL  sample-elsarticle-5p: PDF Author' "$out"
  expect_fail "unclaimed export" "closure: orphan.pdf is not in PDFS" \
    bash -c 'cp example/exports/sample-sc.pdf example/exports/orphan.pdf'

  # Positive half: an untouched tree must PASS. Without this the suite above is
  # satisfied by a checker that fails on everything.
  out=$(bash "$ROOT/scripts/check-content.sh" 2>&1)
  expect_passes 'the untouched tree' '^PASS' "$out"
  grep '^FAIL' <<<"$out" | head -5

  verdict "$rc" 'the content checker rejects every seeded defect and accepts a clean tree.' \
    'the content checker missed a seeded defect; its PASS verdict is worthless.'
}

run_cli "$@"
