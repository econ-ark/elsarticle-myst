# Patches applied to upstream Elsevier classes

Only the CAS bundle is patched. The elsarticle files at the repository root
(`elsarticle.cls` and its three `.bst` files) carry **no patches**: they are
generated verbatim from `original/elsarticle.zip` by `latex elsarticle.ins`, and
check F in `scripts/verify-upstream.sh` regenerates them to prove it wherever
`latex` is installed: locally, and monthly in `upstream-drift.yml`. See [`original/README.md`](original/README.md) for why the two classes have
different provenance.

## CAS

The `cas-sc.cls`, `cas-dc.cls`, and `cas-common.sty` files at the root of
this repository are NOT byte-identical to the corresponding files in
`original/els-cas-templates.zip`. Each patch corrects a defect or
adapts the upstream code for the MyST + XeLaTeX pipeline.

If you re-extract the zip on top of the root, every patch is lost and
the template will either fail to compile or produce subtly broken
output. Do not re-extract.

## Upstream source

| Field | Value |
|---|---|
| Bundle | `els-cas-templates.zip` |
| Version | `cas-sc.cls` / `cas-dc.cls` v2.4 (2024/05/04) |
| `cas-model2-names.bst` | identical to upstream (no patch) |
| Upstream source | <https://www.elsevier.com/researcher/author/policies-and-guidelines/latex-instructions> |
| SHA-256 of the bundle | `36d97da01c6bbd134f315bff6c3de553735e2550444a6ddd4f869ddc67a20757` |
| Provenance and verification | [`original/README.md`](original/README.md) |

## Patches

### `cas-sc.cls`

| Patch | Rationale |
|---|---|
| File header comment changed from `cas-dc.cls` to `cas-sc.cls` | Upstream copy-paste bug; the comment misidentifies the file. |
| `pdfproducer={pdfTeX;}` -> `pdfproducer={}` | MyST renders this template through XeLaTeX, not pdfTeX. The literal `pdfTeX;` string would mislabel the engine in the produced PDF metadata. |
| `\file_if_exist:nTF { inconsolata }` -> `\file_if_exist:nTF { inconsolata.sty }` | Upstream omits the `.sty` extension; the existence test then always returns false, causing a silent fallback to CMR (`\tex_gdef:D \ttdefault { cmtt }`). With the patch, `inconsolata` loads correctly when available. |
| Stray `\AtEndDocument{\hypersetup{pdftitle=..., pdfauthor=...}}` block removed (was commented out upstream) | Cosmetic; the commented block was incomplete and confusing. |
| `stix` loaded only under pdfTeX: the `\file_if_exist:nTF { stix.sty }` test is replaced by a boolean set when the engine is pdfTeX AND `stix.sty` exists | `stix` is the Type1 STIX package for pdfLaTeX. MyST builds with XeLaTeX, where its math encodings come out garbled: minus prints as `*`, `\in` as `Ë`, `\nabla` vanishes. Any TeX installation with `stix` (GitHub's runner, a full TeX Live) loaded it. Under XeLaTeX (measured) the class now takes its existing no-stix branch, the Computer Modern math a TeX without `stix` always got, and the six sample PDFs are byte-identical to that build. `scripts/check-content.sh` fails on a STIX font in any export. |

### `cas-dc.cls`

| Patch | Rationale |
|---|---|
| File header comment changed from `cas-sc.cls` to `cas-dc.cls` | Upstream copy-paste bug. |
| LPPL version reference `1.2` -> `1.3c` | Matches the actual license in `manifest.txt` and the `cas-sc.cls` declaration. The upstream `cas-dc.cls` is the only file in the bundle with the wrong LPPL version. |
| `pdfcreator={LaTeX3; cas-sc.cls; hyperref.sty}` -> `pdfcreator={LaTeX3; cas-dc.cls; hyperref.sty}` | Upstream copy-paste bug; the double-column class's PDF metadata gives the single-column class as creator. |
| `pdfproducer={pdfTeX;}` -> `pdfproducer={}` | Same as `cas-sc.cls`; the engine is XeLaTeX, not pdfTeX. |
| Section comment `% Specific to Single Column` -> `% Specific to Double Column` | Upstream copy-paste bug inside the double-column class. |
| `stix` loaded only under pdfTeX | Same patch and reason as in `cas-sc.cls`. |
| `\LongMaketitleBox[Blind]` -> `\LongMaketitleBox[blind]` | Upstream typo; the key is `blind`, as `cas-sc.cls` writes it. LaTeX reports an unknown key and continues, so a double-blind paper with `longmktitle` printed its authors. `scripts/check-long-title.sh` checks for the author in the blind copy. |

### `cas-common.sty`

| Patch | Rationale |
|---|---|
| Six `\vbox_unpack_clear:N` calls replaced with `\vbox_unpack_drop:N` | `\vbox_unpack_clear:N` was removed from the LaTeX3 kernel in 2022; current kernels provide only `\vbox_unpack_drop:N`. Verified 2026-08-26 with `\cs_if_exist:NTF`: the old name is undefined, the new one is defined. The six calls are in the frontmatter and two-column output branches, which neither stock Elsevier template reaches, so both still compile clean unpatched; the breakage is path-dependent rather than universal, and this patch keeps documents that do reach those branches from dying on an undefined control sequence. An inline comment marks each replacement. |
| `Abstract` environment: record the keyword column's height in `\g_stm_keybox_ht_dim` (with local `\dim_set/_add` in place of `\dim_gset/_gadd`), set the abstract in `\l_stm_abs_body_box` to measure its height, unpack that box so that a long abstract can break across pages, and after it skip down by the keyword height minus the abstract height when the keyword column is the longer | Upstream does not skip after the abstract, so a keyword column longer than the abstract runs into the rule below and the first heading. An earlier version of this patch skipped the keyword height less a fixed five lines, which left 85pt of blank space under a long abstract and 2.5pt under a short one in two columns. With an empty keyword box nothing is skipped. `scripts/check-title-gap.sh` builds both abstract lengths in both layouts and asserts the same gap. Before 1.6.1 the box was placed whole, so an abstract longer than a page was cut; `scripts/check-long-title.sh` checks that every sentence prints. |
| `Abstract` environment: `\hss` added after `\box \g_stm_key_box` inside `\hbox_to_wd:nn { \z@ }` | The keyword box is set in a zero-width box so it overlaps the abstract column. Without `\hss` to absorb its width, TeX reports every title page with keywords as overfull by a quarter of the text width (117pt single column, 123.6pt double) although nothing protrudes. That warning buried real overflows in the compile log. The output is unchanged. |
| Two `\tl_set:Nn` -> `\tl_set:Nx` in the `fig` and `tbl` position-key dispatchers | The right-hand side `\l_keys_key_tl` is itself a control sequence whose value must be fully expanded for the dispatcher to store a string; `Nn` preserves the macro token, `Nx` expands it. Upstream uses `Nn`, which fails for nontrivial position values. |
| Stray `\l_fig_pos_tl` in the table key dispatcher renamed to `\l_tbl_pos_tl` | Upstream copy-paste bug; the table dispatcher was writing into the figure position variable, so table positions would leak into the most recent figure. |
| `\printorcid` body wrapped in `\seq_if_empty:NF \g_stm_orcid_seq` (and the trailing space after `\c_space_token` dropped, which expl3 ignores) | Upstream emits the `orcid(s):` first-page footnote label unconditionally, so a paper without any ORCID prints a footnote reading exactly `orcid(s):` with nothing after it. Verified 2026-08-28 by building a two-author paper with no ORCID field. The sibling `\printcredits` already guards itself the same way, and `\printemails` and `\printurls` guard on an `\int_compare:`, so the omission is specific to `\printorcid` rather than a house style. |

## Verifying the patches

Run the checker, which enforces that these files differ from upstream by exactly
the diffs recorded in `original/patches/`, and nothing else:

```bash
./scripts/verify-upstream.sh            # offline
./scripts/verify-upstream.sh --online   # also re-download from Elsevier
```

It runs in CI on every push and pull request. See
[`original/README.md`](original/README.md) for what each check does and why the
offline checks alone are not enough. To inspect a patch by hand:

```bash
unzip -o original/els-cas-templates.zip -d /tmp/cas_check
diff -u /tmp/cas_check/els-cas-templates/cas-sc.cls cas-sc.cls
```

After deliberately changing a patch, re-record it with
`./scripts/verify-upstream.sh --update` and update the table above in the same
commit.

Expected: only the patches listed above. If `diff` shows nothing, the
patched files have been overwritten by the upstream copies and you need
to restore them from git history.

## Why patches live in the root copy, not as a `.sty` overlay

`cas-common.sty` is loaded by `\RequirePackage{cas-common}` deep inside
`cas-sc.cls` / `cas-dc.cls`, before any user code can run. There is no
hook for a post-load overlay to redefine the `vbox_unpack_*` calls that
appear at preamble time. Replacing the file at root is the only
mechanism that intercepts these calls early enough.

