# `original/` - pristine upstream sources

Unmodified upstream material, kept so the class files at the repository root can
be checked against their source. The build reads none of it. Do not edit these
files, and do not extract a zip over the repository root: that reverts every patch
in [`../PATCHES.md`](../PATCHES.md).

## Contents

| Path | What it is |
|---|---|
| `els-cas-templates.zip` | CAS bundle. |
| `elsarticle.zip` | elsarticle, as DocStrip source plus the three `.bst` files. |
| `cas-sc-template.tex`, `cas-dc-template.tex` | Loose copies of two members of the CAS zip. |
| `SHA256SUMS` | Checksums for the above. |
| `patches/*.patch` | The diffs between upstream and the patched root files. |

## Provenance

| | CAS | elsarticle |
|---|---|---|
| Version | 2.4 (2024-05-04) | 3.5 (2026-01-09) |
| Upstream | Elsevier, [LaTeX instructions for authors](https://www.elsevier.com/researcher/author/policies-and-guidelines/latex-instructions); mirrored to CTAN as `els-cas-templates` | [CTAN](https://ctan.org/pkg/elsarticle) |
| License | LPPL 1.3c or later in `manifest.txt` and most files; 1.2 or later in the bundle README, `cas-dc.cls` and the two samples | LPPL 1.3 or later |
| Root files | `cas-sc.cls`, `cas-dc.cls` and `cas-common.sty` are patched; `cas-model2-names.bst` and `thumbnails/` are upstream's | `latex elsarticle.ins` generates `elsarticle.cls`; the three `.bst` files are copied from the zip |

Elsevier, CTAN and TeX Live all ship the same CAS 2.4, so updating TeX Live does
not replace the patches. Elsevier's third LaTeX family, `ecrc` for Procedia-style
proceedings, is not wrapped here.

### Why CTAN and not Elsevier

Elsevier's instructions page still served elsarticle 3.4 (2024-04-04) on
2026-12-22. Version 3.5 renames `\newcounter{author}` to
`\newcounter{elsarticle@author}`, which fixes a clash on a generic name, and
removes the "Preprint submitted to ..." line at Elsevier's request. For CAS the
Elsevier and CTAN zips were byte-identical on 2026-12-22, so CTAN can anchor both
classes. Its URLs are stable and its JSON API reports the version, while
Elsevier's download URLs change on every republish. TeX Live is a yearly snapshot
of CTAN and would report a new version later.

## Verification

`scripts/verify-upstream.sh` runs in CI on every push and pull request. F needs
`latex`, which that CI lacks, so it runs locally and, with E, monthly in
`upstream-drift.yml`.

```bash
./scripts/verify-upstream.sh              # offline: all but E
./scripts/verify-upstream.sh --online     # adds E, against CTAN
./scripts/verify-upstream.sh --self-test  # rejection test of the checker itself
./scripts/verify-upstream.sh --update     # re-record after a deliberate change
```

| Check | Question it answers |
|---|---|
| A | Is `original/` itself untouched? (against `SHA256SUMS`) |
| B | Are the loose `.tex` files byte-identical to their members in the CAS zip? |
| C | Are the root files claimed unpatched (`.bst`, `thumbnails/`) byte-identical to upstream? |
| D | Do the three patched root files differ from upstream by *exactly* the diffs in `patches/`? |
| F | Do the elsarticle root files regenerate byte-for-byte from `elsarticle.zip`? |
| G | Is every class, style and `.bst` file at the root claimed by exactly one check? |
| E1 | Does CTAN still publish the version we vendor? |
| E2 | Do CTAN's bytes still match our zips? |

Only E looks outside the repository: the other checks also pass on a substituted
`original/` once checksums, patches and root files are regenerated from it.
A failure of E usually means a new upstream release. E2 tries three mirrors and
fails only when every mirror that answered disagrees; when none answers it prints `warn` and passes.

