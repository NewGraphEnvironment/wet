# Code-check round 3 (#270): the upload guard's token, and checks sharing pieces with the producer

## Checklist read

- code-check-python.md: in full (nothing in this diff is Python).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), with closest attention to "A guard that fails toward pass", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "Restore the bug and prove the guard fires" and "One fact derived twice"; none of the `## Rules that stand alone` or Security sections (about 30 headings not read).
- code-check-r.md, by heading: "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "Postgres row order is never fixed unless the query fixes it, ...", "`tolerance` in testthat is RELATIVE, ...", "`identical()` on two reader results tests the reader, not the file", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, ...", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; about 140 headings not read.
- code-check-shell.md, by heading: "Git plumbing calls whose default answers a different question", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's"; about 105 not read.
- code-check-spatial.md, by heading: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; about 115 not read.

## Findings

- **[severity: fragile]** scripts/segment_traits_lib.R:286-289 (`trait_check_status()`), with scripts/segment_traits.R:413 and :415. The status check's expected side takes `bc_fraction`, `coverage` and the eight traits from `r`, which is the parts as read back. Those are the same values the producer's `trait_status()` read (`trait_ws()` copies `up$bc_fraction` and `up$coverage`, and `trait_rows()` copies them onto each segment). So a fault upstream of the rule in those columns moves the stored status and the check's recomputed status together, and the check reads "differing 0". No other check holds the two shares to anything: `trait_check_frame()` compares only `trait_names`, even though the frame's kept stations hold `bc_fraction` and `coverage`; the shared-polygon check covers `trait_names` only; and the tree-count line holds only `no_watershed` and `other_line`. I reproduced it with the lib alone (`/private/tmp/claude-501/s/729607431060/scratchpad/mut.R`). With `bc_fraction` taken from `coverage` in `poly`, a polygon whose true `bc_fraction` is 0.5 is published `own` with `bc_fraction` 1 instead of `partial` 0.5, and `trait_check_status()` returns differing 0. Under that fault the whole build passes. What the report claims: the heading says "none passes through the code that made the parts", and the line says "status of every row, by the rule restated, from columns fetched apart". Only the lookup polygon, blue line, watershed key and the two codes are fetched apart. The shares and traits behind the `partial` and `no_value` arms are the producer's output. (`research/catchment_traits_segments.md` words this precisely, naming the inputs fetched apart; the report line does not.) The rawest input outside the producer is the upstream files, which the check already reads for `codes_up`. Taking `bc_fraction` and `coverage` from them, matched on the lookup polygon, would make the `partial` arm independent of `trait_ws()` and `trait_rows()`.
  - **Rule:** code-check.md "Verification that reads its own output" ; code-check.md "A guard that fails toward pass"

## The mechanism

Rounds 1 and 2 came from one assumption: a check (or a guard) and the thing it checks take one piece from the same place, so a fault in that piece moves both sides together.
- In round 1, the guard's file list and the test that derives it both knew the build's tracked file reads only through what had been written into them. The test derives R and script files from the call graph, but it adds data files by special case, so a file read nobody had listed was in neither.
- In round 2, the status check built its expected side with `trait_status()` and its constant.

The finding above is the same mechanism one step upstream of the rule: the rule is restated, but its inputs are taken from the producer's output, where they should come from the source the producer read.

## The guard's token against what the build reads

PUBLISH's token has three parts: the committed report at HEAD naming `wet commit <built_at>` and the tree's parts digest, with no FAIL; `git diff --name-only <built_at> HEAD -- trait_code_files` empty; and the local tree verifying against its manifest.

| what the build reads | covered by | verdict |
|---|---|---|
| scripts/segment_traits.R, segment_traits_lib.R, temp_baseline_lib.R (sourced) | trait_code_files | covered |
| q_glacier, gl_table, gl_key, f_gl; q_lake, lk_table, lk_key, f_lk; routed_own_line_sql (`tb_take()`) | the three scripts in trait_code_files | covered |
| wet functions reached (bodies, formal defaults and namespace constants followed; the derivation was rerun independently and matches the list exactly: 10 R files, none missing, none extra) | trait_code_files | covered |
| inst/receipt/catchment_fwa_v1.yaml (`wet_receipt_write()` through `system.file()`) | trait_code_files | covered |
| data/checks/temp_baseline_frame.txt (`tb_frame_read()`) | trait_code_files | covered (round 1) |
| NAMESPACE | none | holds exports only, no imports, so it cannot change how a call resolves; not an input that moves values |
| DESCRIPTION; crate's installed schema (held to its release tag); province run, caches and frame rds under WET_DATA_ROOT; fwapg | named in the report and receipt | accepted |
| parts | the digest in the report, verified against the manifest | covered |
| manifest.json beyond the parts, and receipt.json | manifest md5 (receipt) only | parts-only digest by the repo's design (as in discharge, #161); a provenance difference with identical parts is not caught (accepted pattern) |
| an uncommitted edit to segment_traits_lib.R at PUBLISH time (trait_code_files, trait_bucket) | none (the guard diffs commits; PUBLISH has no dirty check) | it cannot change the uploaded bytes, which are verified against the manifest; noted, not a finding |

## Every check against the producer: what it shares

| check | shares with the code that wrote the parts | could a fault there pass? | verdict |
|---|---|---|---|
| `trait_check_frame()` (frame stations, eight traits) | the province run's upstream means; the glacier and lake caches (same files, held equal to the frame's provenance); the lookup table; the cache-row filter (the station recipe's own); `trait_names` (the column contract, also held by `trait_conform()` and crate) | yes, a fault in the run or the caches is in both | shared, and stated. The research says "the station check and the product read one province run" and "they do not prove the traits right as traits". That sentence names only the means, but the caches are shared by the frame, pairwise and product sides alike. It does not compare `bc_fraction` or `coverage` (see the finding). |
| `trait_check_status()` | the restated rule is independent (round 2); `trait_own_line()` is an R restatement independent of the taken SQL; the polygon codes come from the upstream files, not `fwa_watersheds_poly`; the shares and traits come from the parts | yes, for the shares and traits | **finding** (the report claims columns fetched apart) |
| `trait_check_pairwise()` | the same cache objects; the filter rule (restated); codes and `upstream_area_m2` from the producer's in-memory `poly` (pass-through copies of `up`); `pairs` (used only to choose irregular polygons) | a consistent fault in `trait_ws()`'s pass-through area would pass here, but the frame check catches it at stations through `log_area` and cover; a cache fault passes (shared, stated as above) | shared, and stated; the accumulation itself (`wet_fwa_upstream()` against `wet_upstream_sums()`) is independent code |
| point check | `trait_point_pipeline` | yes, by design | shared, and stated (accepted) |
| `trait_orphans()` | polygon ids from the upstream files (via `poly`, pass-through) | no producer logic | independent |
| shared-polygon check | none; reads the parts | holds by construction of `trait_rows()`'s join, so it can fail only if that join breaks | independent (weak by construction) |
| one-per-part check | none; reader against parts (all.equal at its default relative tolerance of 1.5e-8, unlike the read-back's 0) | a reader fault under 1.5e-8 would pass here; the frame check holds the means exactly through the same reader | independent |
| read-back all.equal (tolerance 0) | the frames handed to the writer | writer check only | independent of the trait logic |
| segments count / none twice | a separate count(*) | no | independent |
| main-flow tree rows; measured tree counts | a separate tree query; literal counts | no | independent |
| province run line | the frame's provenance | no | independent |
| `wet_catalog_verify()` of the pending manifest | the manifest written from the same files | integrity only, by design | shared, and stated |

Index, diff and changed files read from file.
