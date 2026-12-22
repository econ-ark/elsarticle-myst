# Elsevier CAS Template for MyST Markdown

A MyST Markdown template for Elsevier journal articles, covering both the CAS (Complex Article Service) classes and the elsarticle class.

![Template Preview](thumbnail.png)

By [Alan Lujan](https://econ-ark.org), Johns Hopkins University and Econ-ARK. Source: [github.com/econ-ark/elsarticle-myst](https://github.com/econ-ark/elsarticle-myst).

## Requirements

- **MyST Markdown**: `mystmd >= 1.6`, from `pip install 'mystmd>=1.6'` (Python 3.9 or later) or `npm install -g mystmd@^1.6` (Node.js 22 or later). Tested against `1.15.0`, the version CI installs.
- **LaTeX Distribution**: TeX Live 2022 or later, or MiKTeX 22.1 or later. Older distributions fail with `Undefined control sequence \vbox_unpack_drop:N`; run `tlmgr update --self --all` or the MiKTeX update wizard.
- **XeLaTeX or LuaLaTeX**: Required for Unicode support. `pdflatex` will emit a warning and silently lose Unicode characters.

## Quick Start

Create a markdown file with frontmatter:

```yaml
---
title: Your Article Title
authors:
  - name: Your Name
    email: you@university.edu
    corresponding: true
    orcid: 0000-0000-0000-0000
    affiliations:
      - id: univ
        name: Your University
    roles:
      - Conceptualization
      - Methodology
keywords:
  - keyword1
  - keyword2
abstract: |
  Your abstract text here.
exports:
  - format: pdf
    template: path/to/elsarticle-myst
    output: article.pdf
    columns: single
---

# Introduction

Your content here...
```

Build the PDF:

```bash
myst build your-article.md --pdf
```

## Template Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `document_class` | choice | `cas` | Which Elsevier class: `cas` or `elsarticle` |
| `columns` | choice | `single` | Layout: `single` or `double` column |
| `citation_style` | choice | `authoryear` | Citation style: `authoryear` or `numbers` |
| `blind` | choice | `none` | Anonymized submission: `none`, `single` (CAS only) or `double`. Blinds the **title block only**, not author names in body text |
| `class_options` | string | (none) | Extra class options appended verbatim. See below |
| `long_title` | boolean | `false` | See "Title blocks longer than one page" |
| `review` | boolean | `false` | Wider line spacing for review copies: double in CAS, 1.5 in elsarticle |
| `elsarticle_layout` | choice | `preprint` | `preprint` (single-spaced), `1p`, `3p`, or `5p` (always two columns). elsarticle only |
| `graphical_abstract` | file | (none) | Path to graphical abstract image. See the limitation below |

### Frontmatter keys, not template options

| MyST key | Becomes | Notes |
|---|---|---|
| `tags` | JEL classification codes | A list like `[D14, C61, G11]`, printed after the keywords as "JEL: ..." |
| `venue.title` | the preprint footer | elsarticle only; CAS has no equivalent |

### Extra class options

`class_options` accepts any option of the class:

- **elsarticle**: `nopreprintline`, `final`, `times`, `endfloat`, `numafflabel`, `lefttitle`, `centertitle`, `reversenotenum`
- **CAS**: `final`

An option that the class does not define prints only a LaTeX warning, `Unused
global option(s)`. `endfloat` does nothing, without a message, when
`endfloat.sty` is not installed, so check the PDF. Avoid `nonatbib`: citation handling assumes natbib.

### Title blocks longer than one page

In a two-column layout, a title block (title, authors, abstract, keywords) that
is longer than one page loses whatever falls below the bottom of the page. The
build still succeeds, and `myst build` prints `LaTeX Warning: Title block cut at
the page end`. Set `long_title: true` to continue the block on the next page.

Rebuild any double-blind, two-column CAS paper made with `longmktitle` before 1.6.1: its title page printed the authors.

### Graphical abstract images must not be 16-bit-plus-alpha PNGs

A PNG that is 16 bits per channel and also carries an alpha channel
disappears from the graphical abstract page under XeLaTeX, with no warning.
Convert it before use:

```bash
magick your-abstract.png -depth 8 your-abstract.png    # keeps transparency
```

### Choosing a class

Use the class named in the journal's instructions. Under `elsarticle` the
template drops what only `cas` supports: CRediT roles, the running short title,
short authors, ORCID links, deceased markers and social links.

## Document Structure

### Frontmatter Fields

```yaml
title: Article Title
subtitle: Optional Subtitle
short_title: Short Title                 # running header
authors:
  - name: Author Name
    email: author@example.com
    orcid: 0000-0000-0000-0000
    corresponding: true                  # "Corresponding author" footnote
    equal_contributor: true              # 2+ such authors share a "contributed equally" footnote
    deceased: false                      # dagger superscript
    note: Author-specific footnote text
    twitter: username
    facebook: https://facebook.com/user  # full URL
    linkedin: https://linkedin.com/in/u  # full URL
    affiliations:
      - institution-id
    roles:                               # CRediT taxonomy: https://credit.niso.org/
      - Conceptualization
      - Writing - original draft
affiliations:
  - id: institution-id
    name: Institution Name
    department: Department
    city: City
    country: Country
keywords:
  - keyword1
  - keyword2
abstract: |
  Abstract text. Markdown formatting and inline LaTeX math both work.
summary: A plain-language summary of the findings.
keypoints:                               # 3-5 items
  - First key finding
  - Second key finding
data_availability: No data were used.
epigraph: |
  > Beware of bugs in the above code; I have only proved it correct, not tried it.
  >
  > -- Donald E. Knuth
funding:
  - statement: Supported by grant XYZ.
parts:
  acknowledgments: Thanks to reviewers.
  declaration: No competing interests.
bibliography:
  - references.bib
```

### Document Parts

MyST hands a template only the parts that it declares. It drops an undeclared part written in the frontmatter without a warning, and leaves an undeclared `+++` part block in the body as plain paragraphs. A custom part exists here only for what MyST has no native key for.

When a paper does not supply a part, MyST moves any body section whose heading matches the part's name, ignoring case, into the part. A closing section titled "Summary" then prints before the first heading. Sections titled "Abstract", "Dedication", "Epigraph", "Declaration", "Keypoints" or "Acknowledgments" (also spelled "Acknowledgements") move too, while "Data Availability" and the plural "Declarations" stay in the body (measured on mystmd 1.11.0). To keep a section in place, retitle it ("Summary and Conclusions") or supply the part in the frontmatter.

| Part | Where it prints |
|---|---|
| `abstract` | The abstract block |
| `summary` | An unnumbered section "Summary" after the front matter, before the first heading |
| `keypoints` | Elsevier's highlights, one `\item` per point |
| `graphical_abstract` | The graphical abstract, as raw LaTeX; for an image, use the `graphical_abstract` option |
| `acknowledgments` | An unnumbered footnote on the first page |
| `dedication` | A footnote on the title, after the funding statement |
| `epigraph` | A quote before the first heading. Write it as a blockquote whose last line is `-- Name`, which becomes the citation |
| `funding` (frontmatter key, not a part) | Each `statement` as the first footnote on the title |
| `declaration` | An unnumbered section "Declarations" after the CRediT statement, before the references |
| `data_availability` | An unnumbered section "Data Availability" after the declarations |
| `biography` | After the references, as raw LaTeX `\bio{}` ... `\endbio` |

Rename the parts of a paper written before 1.5.0, which MyST now drops: `ai_declaration` to `declaration`, `highlights` to `keypoints`, `title_note` to `funding`, and `note` to `acknowledgments`.

Keypoints must be a list, in the frontmatter or as a bullet list in a `+++ {"part": "keypoints"}` block in the body. Paragraphs, or a multi-line `keypoints: |` scalar, become a single highlight.

Parts containing raw LaTeX (`biography`, `graphical_abstract`) go in a `+++` block in the body, since MyST escapes the backslashes of a frontmatter string:

```markdown
+++ {"part": "biography"}

:::{raw:latex}
\bio{}
Author One develops open-source computational tools.
\endbio
:::

+++
```

### Appendices

Open an appendix in the **body** with a raw `\appendix`, then write ordinary headings or include a separate file:

````markdown
```{raw} latex
\appendix
```

:::{include} appendix.md
:::
````

Sections after `\appendix` are lettered A, B, C.

Do not add a `parts.appendix` key: citations inside it would miss the bibliography (see "Known upstream limitations"), and its headings would lose the appendix letter, printing `A.1` as `.1` ([#3034](https://github.com/jupyter-book/mystmd/issues/3034)).

### Known upstream limitations

Three mystmd bugs pass `myst build` at exit 0. Measured on mystmd 1.10.1, 1.11.0 and 1.15.0; each has an open PR. **Retest each entry whenever the pinned mystmd version changes**, and delete any entry whose bug no longer reproduces.

**Four `prf:` kinds vanish from the PDF** ([#3030](https://github.com/jupyter-book/mystmd/issues/3030), PR [#3031](https://github.com/jupyter-book/mystmd/pull/3031)). `algorithm`, `assumption`, `criterion` and `property` blocks are omitted with their `\label`, and any reference to one prints `??`. mystmd 1.15.0 prints `Unhandled LaTeX proof environment` for each. Write algorithms as a `{raw} latex` block (see below) or use another kind.

**Citations inside a frontmatter part never reach the `.bib`** ([#3032](https://github.com/jupyter-book/mystmd/issues/3032), PR [#3033](https://github.com/jupyter-book/mystmd/pull/3033)). MyST excludes `parts:` from the rendered document and harvests the `.bib` from that document, so a work cited only in `parts.abstract` renders as `?`. Cite it in the body too.

**`[Sec %s](#label)` bakes a literal `??` into the `.tex`** ([#3035](https://github.com/jupyter-book/mystmd/pull/3035)). It happens in single-article exports, under any configuration, and LaTeX prints no warning. `scripts/check-content.sh` therefore searches the PDF text for `??`.

### Raw LaTeX: which fence

| Form | Behavior |
|---|---|
| ```` ```{raw} latex ```` (argument) | Prints in the PDF and on the site. Use for content that the site should show: tables, figures, paragraphs. |
| `:::{raw:latex}` (colon) | Prints in the PDF, **invisible on the site**. Use for anything that only steers LaTeX: counter redefinitions, `\bio`/`\endbio`. |

In the argument form, a macro unknown to mystmd's parser is dropped from the site with the message `Unhandled TEX conversion for node of "macro_x"`, and CI fails on that message. When the block only steers LaTeX, move it to the colon form. When the site should show it, keep the argument form and exempt that macro in `check_raw_macros` (`scripts/lib.sh`).

### Escaping

MyST renders some frontmatter fields to LaTeX before the template receives them, and the template escapes the rest.

| Field | Handling |
|---|---|
| `abstract`, every `parts.*`, body content | Escaped by MyST. The template must not escape these again. |
| `title`, `subtitle`, `short_title`, `keywords` | `esctext()`: `&`, `%` and `#` only, so `$x_1$` and `$\alpha$-mixing` still typeset. A literal `_` outside mathematics must be written `\_`. |
| `authors[].name`, `.note`, `.roles`, all `affiliations[].*`, `tags` (JEL), `venue.title`, `funding[].statement` | `esc()`: every special. These never carry mathematics. |
| `authors[].email`, `.url`, `.orcid`, social links | Verbatim. Escaping `_` or `%` breaks the class's link. A literal `%` or `#` here breaks the build; percent-encode it. |

### What CI asserts

CI installs no TeX. It renders every export to `.tex` and checks the committed PDFs, which come from a local build: a TeX Live of a different year breaks columns differently. The rows marked "local" need TeX and run in `scripts/check-pdfs.sh`, which rebuilds the six PDFs first. Run it before committing a change to the template, the classes or the sample. Each script takes `--self-test`, except `check-pdfs.sh`.

| Gate | What it catches |
|---|---|
| `check-render.sh` | A template render abort, or a raw block that mystmd cannot parse. |
| `jtex check` | A package missing from `packages:`, which MyST would load a second time. |
| `verify-upstream.sh` | A vendored class that differs from upstream by anything except the patches in `PATCHES.md`. |
| `check-escaping.sh` | A field escaped twice or not at all, and an absent field that breaks the render. |
| Compile-log grep (local) | A LaTeX error, an undefined reference or citation, or an overfull box; mystmd prints "Exported PDF" even when xelatex fails. natbib prefixes its warnings `Package natbib Warning:`, so the pattern is the bare `Warning: Citation`. |
| Build-log grep (local) | A bibtex warning, a bibtex that never ran, or a render error, after which mystmd exits 0 and leaves the old PDF on disk. |
| `check-math-macros.sh` (local) | A math macro whose package nobody loads, and a template line that MyST has made unnecessary. |
| `check-title-gap.sh` (local) | Space under the CAS title block that depends on the abstract's length. |
| `check-long-title.sh` (local) | A long title block cut without a warning, or an author named in its blind copy. |
| `check-parts.sh` | A part, `class_options` or `long_title` that does not reach the `.tex`. |
| `check-content.sh` | A PDF with missing text, an unresolved `??`, an appendix number without its letter, wrong metadata, a STIX font or a lost title-note mark. Before committing rebuilt PDFs, read how their text changed with `--diff`. |
| `check-ink.sh` | A blank graphical abstract. |
| `endfloat` / `doubleblind` checks | A class option without effect in the PDF. |

## Supported LaTeX Packages and Environments

Raw LaTeX that needs a package outside the `packages:` list in `template.yml`, such as `threeparttable`, `longtable`, `tabularx`, `rotating` or `subcaption`, fails on an undefined environment unless that package is loaded as well. Some listed packages load only under one class, option or engine.

## Example

To build `example/sample-article.md`, which demonstrates the features:

```bash
cd example
SOURCE_DATE_EPOCH=1756400000 FORCE_SOURCE_DATE=1 myst build sample-article.md --pdf
```

The PDFs in `example/exports/` are tracked. XeTeX stamps each one with its build time; the fixed epoch, the constant in `scripts/check-pdfs.sh`, makes a rebuild with unchanged sources reproduce the committed file exactly.

## License

| Component | License | File |
|---|---|---|
| The template, scripts and workflows | [MIT](https://opensource.org/licenses/MIT) | `LICENSE` |
| The documentation and the sample article | [CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/) | `LICENSE-CONTENT` |
| Elsevier's classes, styles and icons, three of them modified | LPPL, [1.3c](https://www.latex-project.org/lppl/lppl-1-3c/) or later (CAS), 1.3 or later (elsarticle) | `LICENSE-LATEX` |

Elsevier does not maintain or endorse this template. Please report problems with it in this repository.

