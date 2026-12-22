#!/usr/bin/env bash
# Check papers whose title block is longer than one page.
#
#   scripts/check-long-title.sh              build the fixture PDFs and assert
#   scripts/check-long-title.sh --self-test  seed each past defect into a copy of
#                                            the template; each must be caught
#
# LaTeX clips a two-column title block at the page end and exits 0. The abstract
# must print whole wherever the title block can break, `myst build` must print a
# warning where it cannot, and a blind copy with a long title must not print the authors.

set -uo pipefail

# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

SENTENCES=110
CUT='LaTeX Warning: Title block cut at the page end'

# Build the fixture in $2 against template $1 with the export options $3.
build_paper() {
  mkdir -p "$2"
  cat > "$2/p.md" <<MD
---
title: Long Title Fixture
authors:
  - name: Pat Probename
    affiliations: [Department of Fixtures]
keywords: [one, two]
abstract: $(seq -f 'Sentence ABS%03g says something plain about saving.' 1 "$SENTENCES" | tr '\n' ' ')
exports:
  - {format: pdf+tex, template: $1, output: out/p.pdf, $3}
---

# Introduction

Body text.
MD
  render_pdf "$2" p.md >&2
}

text_of() { pdftotext "$1/out/p.pdf" - 2>/dev/null; }

# Every abstract sentence prints in the paper built in $2, with no warning.
judge_whole() {
  local n
  n=$(text_of "$2" | grep -oE 'ABS[0-9]{3}' | sort -u | wc -l)
  if [ "$n" -ne "$SENTENCES" ]; then bad "$1: $n of $SENTENCES abstract sentences printed"; return; fi
  if grep -qF "$CUT" "$2/build.log"; then bad "$1: a warning on a whole abstract"; return; fi
  ok "$1: the whole abstract prints"
}

# The build in $2 warns that the title block is cut.
judge_warns() {
  if grep -qF "$CUT" "$2/build.log"; then ok "$1: myst build warns"; else bad "$1: no warning from myst build"; fi
}

# The author prints in the open copy $2 (the control) and not in the blind copy $3.
judge_blind() {
  if ! grep -q Probename <<<"$(text_of "$2")"; then bad "$1: the open copy has no author, so the blind check proves nothing"; return; fi
  if [ ! -s "$3/out/p.pdf" ]; then bad "$1: the blind copy did not build"; return; fi
  if grep -q Probename <<<"$(text_of "$3")"; then bad "$1: the blind copy prints the author"; return; fi
  ok "$1: the blind copy prints no author"
}

run_checks() {
  local root=$1 w els='document_class: elsarticle, columns: double, elsarticle_layout'
  w=$(mktemp -d)
  # Build every fixture side by side: none depends on another.
  build_paper "$root" "$w/sc" 'columns: single' &
  build_paper "$root" "$w/sc-on" 'columns: single, long_title: true' &
  build_paper "$root" "$w/dc" 'columns: double' &
  build_paper "$root" "$w/dc-on" 'columns: double, long_title: true' &
  build_paper "$root" "$w/dc-blind" 'columns: double, long_title: true, blind: double' &
  build_paper "$root" "$w/3p" "$els: 3p" &
  build_paper "$root" "$w/3p-on" "$els: 3p, long_title: true" &
  build_paper "$root" "$w/5p-on" "$els: 5p, long_title: true" &
  build_paper "$root" "$w/preprint" "$els: preprint" &
  build_paper "$root" "$w/preprint-on" "$els: preprint, long_title: true" &
  build_paper "$root" "$w/preprint-review" "$els: preprint, long_title: true, review: true" &
  wait
  judge_whole 'CAS single column' "$w/sc"
  judge_whole 'CAS single column, long_title' "$w/sc-on"
  judge_whole 'CAS double column, long_title' "$w/dc-on"
  judge_whole 'elsarticle 3p, long_title' "$w/3p-on"
  judge_whole 'elsarticle 5p, long_title' "$w/5p-on"
  judge_whole 'elsarticle two-column preprint, long_title' "$w/preprint-on"
  judge_whole 'elsarticle two-column preprint, long_title and review' "$w/preprint-review"
  judge_warns 'CAS double column' "$w/dc"
  judge_warns 'elsarticle 3p' "$w/3p"
  judge_warns 'elsarticle two-column preprint' "$w/preprint"
  judge_blind 'CAS double column, long_title' "$w/dc-on" "$w/dc-blind"
  rm -rf "$w"
}

do_check() {
  require_pdftotext || return 1
  run_checks "$ROOT"
  verdict "$fail" 'a title block longer than a page prints whole or warns, and stays blind.' \
    'see above. Check LongMaketitleBox and Abstract in cas-common.sty and the warnings in template.tex.'
}

do_self_test() {
  local rc=0
  expect_control_passes
  seed_defect 'a CAS abstract that cannot break' 'abstract sentences printed' run_checks cas-common.sty \
    replace_fixed '\vbox_unpack_drop:N \l_stm_abs_body_box' '\box_use_drop:N \l_stm_abs_body_box'
  seed_defect 'the [Blind] typo of upstream' 'prints the author' run_checks cas-dc.cls \
    replace_fixed '\LongMaketitleBox[blind]' '\LongMaketitleBox[Blind]'
  seed_defect 'no warning on a cut title block' 'elsarticle 3p: no warning' run_checks template.tex \
    replace_fixed 'Title block cut' 'Nothing to see'
  seed_defect 'the one-column title routine in a two-column preprint' 'two-column preprint, long_title: .*sentences printed' run_checks template.tex \
    replace_fixed '[# if two_col_preprint #]final,[# endif #]' ''
  verdict "$rc" 'the long-title checker rejects every seeded defect and accepts the untouched template.' \
    'the long-title checker missed a seeded defect; its PASS verdict is worthless.'
}

run_cli "$@"
