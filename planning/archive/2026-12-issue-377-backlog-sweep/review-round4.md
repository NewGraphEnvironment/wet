# Review, round 4 (enumeration): round 3's fixes, and each gate answer against its dependents

## Checklist read

- index: the headings of all five files, and the first sentences as the repo's `CLAUDE.md` carries them.
- `code-check-python.md`: in full (no Python in the diff).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (evidence blocks and table rows skipped), and "Documentation Staleness"; the other 24 H3s by heading only.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package"; 137 not read (no R in the diff).
- `code-check-shell.md`: none; 77 not read (no shell in the diff).
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; 101 not read.
- Code read for set B: `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `scripts/discharge_publish_own.R`, `scripts/segment_point_trees.R`, `data-raw/traits_example_data.R` and `R/wet_segment_traits.R` in full; `scripts/discharge_publish.R` to the daily checks; `scripts/discharge_publish_lib.R`, `scripts/segment_lut_area.R` and `R/wet_db_load.R` in part.

The whole-branch diff was not read end to end: sections 63 and 64 were read as they stand, with round 3's fix diff. Index, fix diff and changed sections read from file.

## Findings

- **[severity: fragile]** planning/backlog.md:1620 (section 63, "Every file in `trait_code_files`, the help in `R/wet_segment_traits.R` and `R/wet_segment_monthly.R` among them, is edited before the build ... so the help is worded to be true before and after the upload ... If it is held, batch 64 uploads it"), and the gate's last question ("or held until then"); the same in #378. A defect INSIDE round 3's fix: it carries the held answer to the help and not to the reader's code, which is in the same file. Held together with "a column" or "a `v2`", the answers break `wet_segment_traits()` for everyone, from move 49's merge until move 50's upload, which also waits on move 25.
  - Why the reader has to change with the build: `tests/testthat/test-wet_segment_traits.R:56-57` requires `wet_traits_cols` and `wet_traits_id` to equal the build's `trait_cols` and `trait_id`. `data-raw/traits_example_data.R:36` stops on other columns, and the build's own checks read the new tree through `wet_segment_traits()`, which refuses a catalog whose ID is not `wet_traits_id`. So the edit is made before the build, as the sentence says, and merges with move 49.
  - What happens then: the reader names every column in its query, and the live tree has no new one. Tried on the bundled example tree with one more name in `wet_traits_cols`: `Binder Error: Referenced column "area_source" not found in FROM clause!`. With a `v2`, `wet_catalog(tree = "catchment")` asks for a manifest that is not there (`could not read .../catchment/fwa/v2/manifest.json: HTTP 403`).
  - Why nothing shows it: the tests and the build's checks read the example tree and the local tree, so all pass. The text tells the builder that the help is what must hold before and after, and it offers the owner "held" with no cost named.
  - A status, or the help alone, does not break it: the columns and the ID stay as they are.
  - Remedy: say in section 63's sentence and gate, and in #378, that a held tree with a column or a `v2` needs a reader that still reads the live tree until the upload (a missing column read as `NA`, the default manifest left at `v1`), or that those two answers go with uploading when built.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Written data outlives the fix"

## Enumeration

Set A: 27 claims. Set B: 8 questions, 18 answers, each walked for batch 63 and then batch 64. One finding, A6 with B12.

### Set A: what round 3's fixes wrote or changed

Section 63 and #378
1. The help and the research file say segments on one polygon share their traits: held (`R/wet_segment_traits.R`, "The recipe"; `research/catchment_traits_segments.md`, by round 3).
2. `research/temperature_network_model.md` says every segment's traits are read at its polygon: held (its "Catchment traits per segment" row).
3. The two trees agree today and disagree from this upload until batch 64's: held (both join the lookup). With a `v2` it is `v2` beside the old `v1`, and `v1` still agrees.
4. Both help files named are in `trait_code_files`: held (`scripts/segment_traits_lib.R:206`).
5. The upload refuses a listed file changed since the build: held (`scripts/segment_traits.R:87`).
6. "So the help is worded to be true before and after the upload": true of the help, short of the reader's code. The finding.
7. Uploaded when built, both helps say the trees differ and batch 64 takes it out: held (carried in section 64, item 15).
8. The flow readers' files key PR #337's inputs cache: held (`scripts/temp_flow_lib.R:182` on its branch names both).
9. If held, batch 64 uploads it: held (item 14).
10. Touches: `research/temperature_network_model.md` added: held.
11. Touches: `DESCRIPTION` for a `v2`: held (it states crate's floor, `>= 0.22.0`).
12. Touches: "a column or a status" for the example's files: held (`data-raw/traits_example_data.R:39` needs every status but `no_value`).

Section 64 and #379
13. "Two more of batch 63's answers carry over": held; `v1` or `v2` is carried by the crate sentence and the gate.
14. A held tree goes up before the flow tables, from a checkout with no listed file changed, with batch 63's steps after the upload: held (`scripts/segment_traits.R:87-96`: the guard reads HEAD, and HEAD must hold the build's report).
15. If uploaded, the note comes out of both trees' help: held. `scripts/discharge_publish.R`'s upload refuses any change under `R/` since its build, so the edit goes before that build or after the upload; the text does not say otherwise.
16. The answer on the 362 and the 812 sets the rule's segments here, and so the 600 and the 3: held (`sla_rule_area()` and `sla_picks()` work over the case).
17. A marked row or a `v2` needs a crate release: held (`scripts/discharge_publish.R:172-183`; `publish_part_prepare()` requires crate's columns exactly).
18. Three searches, the third for prose on the pick counts and `runoff_mm`'s area: held (it finds `research/water_balance_method.md:271` and `:279`, `research/discharge_publish.md:136` and `:160`, `CLAUDE.md`).
19. Four scripts work out routed PCIC's runoff at the gauges from the stations file's area: held for the scripts that score or publish it (`scripts/pcic_routed_compare.R:69`, `scripts/gauge_monthly_compare.R:205-212`, `data-raw/segment_vignette_data.R:163`, `data-raw/monthly_vignette_data.R:361-367`). `scripts/channel_scale_pilot.R:722` works it out once more as a guard over the bundle's own area, for a report kept as a record. Others read it from a bundle.
20. They do not use the published `runoff_mm`: held (all four start from `q_m3s`).
21. Any change to that area goes in before the tables are made: held (`scripts/pcic_routed_compare.R` is not in `publish_own`, so a later edit makes the build refuse the tables).
22. It would move 8 calibration gauges, 07FD004 the furthest at 6.3 %: held (`data/checks/segment_lut_area.txt`: 11 gauges in the case, 3 of them publishing the balance; the 8 with routed flow are round 3b's item 33).
23. Touches: "the row is marked or the answer is a `v2`": held.
24. Touches: the two catchment reports if held: held (the upload rewrites the first, the rerun the second).
25. Touches: the catchment help and research file if uploaded first: held.
26. Touches: `research/water_balance_method.md` in, and the condition on `scripts/gauge_monthly_compare.R` out: held; the default leaves that script alone and the text names all four if the plan does not.
27. Both bodies against their sections: held (compared by script: the prose, Touches and gates are the same words).

### Set B: each gate answer against each batch

How a row is marked
1. A column. Batch 63: said (crate release first, example files, `DESCRIPTION`). Batch 64: said. Left open: `wet_db_load()` refuses parts with a new column into a table loaded before, with a message that says so. With "held": misleads, the finding.
2. A status. Batch 63: said; the reader keeps working. Batch 64: said, as a marked row; the flow schemas have no status column, so there it is a new column.
3. The help alone. Batch 63: said; `log_area`'s wording in crate's schema still changes. Batch 64: held; the flow schemas say "the segment's upstream area", which stays true.

The shares and means
4. Kept at the polygon's outlet. Batch 63: said. Batch 64: nothing depends on it.
5. Gone to missing. Batch 63: left open, not a finding. `trait_status()` would turn the case's 52,280 `own` rows into `no_value`, and the status check would agree, so this answer marks the row by itself; the plan should tell the owner. The station check on the five gauges and the shared-polygon check would both fail on the other traits too, which leads the builder to it. Batch 64: nothing depends on it.

The 362 falls and the 812 areas
6. Accepted. Batch 63: said. Batch 64: the counts stand as written.
7. Left as published. Batch 63: left open, which segments then keep the area and what the new check calls the case. Batch 64: said, item A16.

`v1` or `v2`
8. A correction in `v1`. Batch 63: said, with what undoing costs. Batch 64: said, in its gate.
9. A `v2`. Batch 63: said (crate, the files by a search). The build finds no live `v2` to compare with, and its live-build line then reads "could not read", which fails nothing. Batch 64: said (`is_default`, crate, the files by a search); the watershed parts are compared with the `v1` manifest, the live one then. With "held": misleads, the finding.

When the catchment tree goes up
10. When built. Batch 63: said. With a column in `v1` the released reader still works, since it names its own columns. Batch 64: said, item A15.
11. Held, with a status or the help alone. Batch 63: said. The report's live-build line still names the live digest, so `scripts/segment_lut_area.R` and `scripts/segment_point_trees.R` run in the meantime. Batch 64: said, item A14.
12. Held, with a column or a `v2`. Batch 63: misleads, the finding. Batch 64: its upload ends the break; nothing there warns of it.

The balance's depth (batch 64)
13. The polygon's kept. Batch 63: nothing depends on it. Batch 64: said, 603 segments.
14. The segment's own. Batch 63: nothing depends on it. Batch 64: said to be new work with its own count.

Batch 64's upload
15. Over `v1` in place. Batch 63: nothing further. Batch 64: said, with what undoing costs.
16. A `v2` beside it. Batch 63: one answer for both trees, said. Batch 64: said.

The area behind routed PCIC's scores at the gauges (the plan's, not the owner's)
17. Kept. Batch 64: said.
18. Changed. Batch 64: said, items A19 to A22.
