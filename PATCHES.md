# Patches applied to upstream Elsevier classes

Only `cas-sc.cls`, `cas-dc.cls` and `cas-common.sty` are patched. The tables list
every change except whitespace and added comments.
[`original/README.md`](original/README.md) records where the upstream files come
from and how `scripts/verify-upstream.sh` checks them.

## Patches

The LPPL requires a modified file to say so. Each header has a notice that
summarizes its changes, and both classes print "modified by elsarticle-myst" in
the log.

### `cas-sc.cls`

| Patch | Rationale |
|---|---|
| File header comment changed from `cas-dc.cls` to `cas-sc.cls` | Upstream copy-paste bug. |
| `pdfproducer={pdfTeX;}` -> `pdfproducer={}` | MyST builds with XeLaTeX, so upstream put the wrong engine in the PDF metadata. |
| `\file_if_exist:nTF { inconsolata }` -> `\file_if_exist:nTF { inconsolata.sty }` | Without the extension the test is always false, and the class falls back to `cmtt` without a warning. |
| Stray `\AtEndDocument{\hypersetup{pdftitle=..., pdfauthor=...}}` block removed (was commented out upstream) | Dead code. |
| `stix` loaded only under pdfTeX: the `\file_if_exist:nTF { stix.sty }` test is replaced by a boolean set when the engine is pdfTeX AND `stix.sty` exists | `stix` targets pdfLaTeX. Under XeLaTeX its math comes out garbled: minus prints as `*` and `\nabla` vanishes. The class now takes its Computer Modern branch there. |

### `cas-dc.cls`

| Patch | Rationale |
|---|---|
| File header comment changed from `cas-sc.cls` to `cas-dc.cls` | Upstream copy-paste bug. |
| LPPL version reference `1.2` -> `1.3c` | Matches `manifest.txt` and the other class files. |
| `pdfcreator={LaTeX3; cas-sc.cls; hyperref.sty}` -> `pdfcreator={LaTeX3; cas-dc.cls; hyperref.sty}` | Upstream copy-paste bug. |
| `pdfproducer={pdfTeX;}` -> `pdfproducer={}` | As in `cas-sc.cls`. |
| Section comment `% Specific to Single Column` -> `% Specific to Double Column` | Upstream copy-paste bug. |
| `stix` loaded only under pdfTeX | As in `cas-sc.cls`. |
| `\LongMaketitleBox[Blind]` -> `\LongMaketitleBox[blind]` | Upstream typo. LaTeX reports an unknown key and continues, so a double-blind paper with `longmktitle` printed its authors. |

### `cas-common.sty`

| Patch | Rationale |
|---|---|
| Six `\vbox_unpack_clear:N` calls replaced with `\vbox_unpack_drop:N` | The LaTeX3 kernel removed `\vbox_unpack_clear:N` in 2022. All six calls are in `\ProcessLongTitleBox`, so only a paper with `longmktitle` fails without the patch. |
| `Abstract` environment: set the abstract in a box, compare its height with the keyword column's (now kept in `\g_stm_keybox_ht_dim`), unpack the box, and skip the difference when the keyword column is the longer | Upstream adds no such skip, so a longer keyword column runs into the rule below and the first heading. The box is unpacked so that a long abstract can break across pages. |
| `Abstract` environment: `\hss` added after `\box \g_stm_key_box` inside `\hbox_to_wd:nn { \z@ }` | The keyword box is wider than its zero-width container by design. Without `\hss`, TeX reports every title page with keywords as overfull, which buried real overflows in the compile log. The output is unchanged. |
| Two `\tl_set:Nn` -> `\tl_set:Nx` in the `fig` and `tbl` position-key dispatchers | `Nn` stores the macro `\l_keys_key_tl`; `Nx` stores its value, the position string. |
| Stray `\l_fig_pos_tl` in the table key dispatcher renamed to `\l_tbl_pos_tl` | Upstream copy-paste bug; table positions leaked into the figure variable. |
| `\printorcid` body wrapped in `\seq_if_empty:NF \g_stm_orcid_seq` | Upstream prints the footnote label `orcid(s):` even in a paper without ORCIDs. |

## Changing a patch

Run `./scripts/verify-upstream.sh --update` and update the tables above in the
same commit.

