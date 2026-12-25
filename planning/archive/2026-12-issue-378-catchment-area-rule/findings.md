# Findings — Backlog move 49: The catchment tree's area on segments measured further down their river (#378)

## Issue context

**If we do it:** a segment partway up a river reads its own upstream area in `wet_segment_traits()`, so area no longer jumps up and back down along the upper Bulkley, and the two answers the flow tables also need (whether a row says which area it carries, and how the case is counted after a rebuild) are settled. **If we never do:** 53,833 main-flow segments (1.2 %) keep the area at the outlet of a polygon coded below them, 7,415 of them more than double their own, with the documentation saying so.

Order: `planning/backlog.md`, move 49. Run `/planning-init <this issue>`: one phase per batch, one PR. It waits on no move. It shares `CLAUDE.md` with moves 25, 44 and 45 (and `research/README.md` with 25 and 45, `research/catchment_traits_segments.md` with 45), and whichever merges second brings main in. Move 50 waits on it.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 49, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 63: the catchment tree's area on segments measured further down their river

**Why here:** #373 builds the rule the owner chose on 2026-12-22: a segment on its polygon's own line, whose lookup polygon has a local code below the segment's own, takes `log_area` from the main-flow tree's `upstream_area_ha`; every other segment keeps the area it has. That is 53,833 main-flow segments, 37,102 of them now more than 5 % off (`data/checks/segment_lut_area.txt`). The rule's functions exist (`sla_class()`, `sla_rule_area()`); the build and its checks do not use them. The tree is built on the province run the live one names, `768876badf`, which is set aside and reached from a worktree of links, as `CLAUDE.md` says. The main-flow tree carries no fwapg commit, so the build and its receipt name it by an md5 of what they read, as the count does, and name the lookup beside it, which that md5 does not cover.

What the build meets. The station check holds `log_area` to the temperature baseline's frame within a relative 1e-12, and five of the 209 gauges are in the case (08JB002, 08LE020, 08LF033, 08NE039, 08NL050, all within 0.2 %); the owner left the baseline as it is, so the check names those five and holds them to the tree's area. The status and share checks restate the rule from the lookup, so the area needs a check of its own that does not pass through the build's code: every row in the case equal to the tree's area, every other row equal to the live build's. The check that each polygon carries one set of traits (`chk_shared` in `scripts/segment_traits.R`) counts `log_area` in the set, so it would fail: it leaves the area out in the case, and the help and the research file, which say segments on one polygon share their traits, are reworded, and so is `research/temperature_network_model.md`, which says every segment's traits are read at its polygon. crate's schema describes `log_area` as accumulated over the polygons, so its wording (and a column, if the owner wants one) goes in a crate release first, since the build reads the schema at the installed release's tag. `trait_code_files` sits in `scripts/segment_traits_lib.R`, so the edit stales the air tree's code list as well: that tree is not rebuilt here, and its next upload needs a build. `scripts/segment_lut_area.R` takes the published area from this tree, for its flow counts too, so after the upload it finds no gap and cannot count what batch 64 changes: the batch gives it the polygon's area from the province run (`upstream_area_m2`, which both builds read and neither upload changes), or keeps the 2026-12-22 report as the record before and makes the script a check that the rule holds. Today the two trees agree on these segments, both at the polygon's outlet; they disagree from this tree's upload until batch 64's. Every file in `trait_code_files`, the help in `R/wet_segment_traits.R` and `R/wet_segment_monthly.R` among them, is edited before the build, since the upload refuses a listed file changed since, so the help is worded to be true before and after the upload. If this tree is uploaded when built, the help of both trees says they differ until batch 64 uploads, and batch 64 takes that out; the flow readers' files also key PR #337's inputs cache, so the edit stales it if that has merged. If it is held, batch 64 uploads it. It can be held only with neither a column nor a `v2`: either changes what `wet_segment_traits()` asks for, and a test holds the reader to the build, so the merged reader would fail on the live tree until the upload. After the upload `scripts/segment_point_trees.R` reruns, since it holds the live digest; knowledge's reader records the build it read, so it is told of the new one by an issue there. Split from move 47, so it joins a move other than that one.

**Touches:** `scripts/segment_traits.R`, `scripts/segment_traits_lib.R`, `tests/testthat/test-segment_traits_lib.R`, `scripts/segment_lut_area.R`, `scripts/segment_lut_area_lib.R`, `tests/testthat/test-segment_lut_area_lib.R`, `data/checks/segment_traits_768876badf.txt`, `data/checks/segment_lut_area.txt`, `data/checks/segment_point_trees.txt`, `inst/receipt/catchment_fwa_v1.yaml`, `R/wet_segment_traits.R`, `man/wet_segment_traits.Rd`, `research/catchment_traits_segments.md`, `research/temperature_network_model.md`, `research/README.md`, `CLAUDE.md`; only if this tree is uploaded before batch 64's, `R/wet_segment_monthly.R`, `R/wet_segment_daily.R`, `man/wet_segment_monthly.Rd`, `man/wet_segment_daily.Rd`, `research/discharge_publish.md`; only if the answer is a `v2`, `DESCRIPTION` and the files that name the dataset IDs, which the plan lists by a search; only if a column or a status is added, `data-raw/traits_example_data.R`, `inst/extdata/traits_example.csv`, `tests/testthat/test-wet_segment_traits.R`, `tests/testthat/test-wet_db_load.R`, `DESCRIPTION`

**Decided at the gate:** the owner's: whether a row says which area it carries, by a column or a status (stored data, and a crate schema change that the flow tables would follow) or by the help alone; whether a row may hold an area at the segment beside shares and means at the polygon's outlet, with the help saying so, or those go to missing; whether the 362 places where the rule makes a new fall (it mends 2,642 of 4,053 and leaves 1,411) and the 812 segments whose tree area is a share of a polygon by length are accepted and said in the help, or keep the published area; whether the change is a correction inside `v1`, which overwrites the published tree in place (the earlier parts are not kept, so undoing it means building them again), or a change of meaning, which by `research/discharge_publish.md`'s version rule lands as `v2` beside `v1` and keeps the old numbers readable, one answer for both trees (on the flow tables a `v2` also renames `pick` to `is_default`, as that file records, which changes the S3 prefix, crate's schema, the Postgres table and the query fresh reads it with); and whether this tree is uploaded when built, the two trees disagreeing until batch 64's upload, or, with neither a column nor a `v2`, held until then.

| issue | title |
|---|---|
| #373 | Catchment tree: give segments measured further down their river the main-flow tree's own area |

**Notes for the plan** (from the review of #377, not in `planning/backlog.md`): if the gate's answer is that shares and means go to missing on these segments, the build's own status rule, `trait_status()`, turns the 52,280 of them now marked `own` into `no_value`, so that answer already marks the rows and no new column or status is needed to tell them apart. Tell the owner so when the two questions are asked together.



## Measured while planning (2026-12-24)

Read-only, on the live catchment tree (parts md5 `e03da9dd748252dabf0fa53fac9da59c`) and the database `data/checks/segment_lut_area.txt` was made on. The counts agree with that report: 53,833 in the case, 4,053 falls as published, 1,773 under the rule, 2,642 mended, 362 added.

**The rule and its two exceptions** (places where area falls by over 1 % going downstream, main-flow segments on their own line):

| | falls | mended | left | added |
|---|---:|---:|---:|---:|
| as published | 4,053 | | | |
| the rule on every segment in the case | 1,773 | 2,642 | 1,411 | 362 |
| the 812 estimated areas keep the published one | 2,111 | 2,352 | 1,701 | 410 |
| case segments beside a new fall keep the published one, repeated until none is left (577 segments, 12 rounds) | 1,522 | 2,531 | 1,522 | 0 |

- The 362 new falls: half are under 4.4 %, 167 over 5 %, 97 over 10 %, 36 over 25 %, 12 over 50 %. In 339 the lower segment is in the case and the upper one carries its own code; in 23 it is the other way round.
- The falls published now are larger: a median of 6.7 %, a quarter of them over 26 %.
- The 812 estimated areas have a median of 0.29 km² where 4.74 km² is published; 788 are published at more than double.
- No segment in the case lacks a tree area or has one of zero. The smallest is 3.3e-5 km²; 15 are under 0.001 km², against 377 tree segments outside the case that already publish such an area.
- 20,491 polygons are read by a segment in the case, 17,386 of them also by a segment outside it. So the check that each polygon carries one set of traits would fail on most of them unless it leaves the area out.
- Local codes compared as C-order text give the database's ltree order on all 4,507,427 tree segments with a polygon, so the area check can restate the rule without ltree.

**The frame:** the tracked frame is `df0de9be8a` (the live build's report names the one before it, `edfbc29809`), on the same province run and the same glacier and lake caches. The same five of its 209 stations are in the case, all `own`; frame against tree, log10 km²: 08JB002 3.602142 and 3.602397, 08LE020 3.021240 and 3.020740, 08LF033 4.597414 and 4.597391, 08NE039 2.541741 and 2.540914, 08NL050 2.596750 and 2.596041.

## Read while planning

- **Two scripts take the one file matching `data/checks/segment_traits_*.txt`** (`scripts/segment_lut_area.R`, `scripts/segment_point_trees.R`) and stop on a second, so no new report may carry that prefix.
- **`wet_db_load()` refuses a table whose columns differ from the parts',** saying a new schema version belongs in a new table. With a column added inside `v1`, a table loaded earlier has to be dropped first. The province's catchment table has not been loaded, as far as the research file records.
- **crate's decision note for the dataset says "New traits are new columns; a redefined trait is a new version",** and `research/discharge_publish.md` says a version bumps when a column changes meaning. A correction inside `v1` has to answer both.
- **crate names a column that says where another came from `<column>_source`** (`channel_width_source`, `mad_m3s_source` in the habitat schema). `area_source` is offered in place of `log_area_source` because the flow tables, which would carry the same column, have no area column.
- **Ten files in `trait_code_files` have changed since the live build's commit,** so the tree needs a build before any upload, whatever is decided here.
- **`scripts/segment_lut_area_lib.R` calls `wet_source_pick()`,** so once the build sources that lib, the code-list test adds `R/wet_source_pick.R` too, and the next move's edits to either file stale this tree's list.
- **The project outside wet that reads the tree** sets each segment's size class from `log_area` for one watershed group, and records the build's digest.
- **Open work next to this:** the fwapg fork has two open issues on the lookup (streams with no row, midpoints on a polygon's edge), whose fixes would change which segments are in the case; neither has a pull request. PR #337 is open: its inputs cache is keyed on both flow readers' files, and it has not merged.

## Built and checked (2026-12-25)

The build at b3a715f8 on crate 0.27.0: 4,907,441 rows, 246 parts, 327,510,628 bytes, parts md5 `9e1dbd86c6d8a9e4d032401185249c1e`; every check passes. 53,833 rows carry the main-flow tree's area (52,280 `own`, 1,553 `partial`). A rehearsal two code commits earlier gave the same parts.

Against the build before (`data/checks/segment_area_compare.txt`): no row differs in any other column, and no `log_area` outside the 53,833. The size table is the 2026-12-22 count's, line for line.

**Each check run on a mutated copy of the parts as read back** (differences counted; the area check, the one-polygon check, the frame check):

| mutation | area | one polygon | frame |
|---|---:|---:|---:|
| as built | 0 | 0 | 0 |
| the rule not applied: every row the polygon's | 53,833 | 0 | 10 |
| the case left and 15 other rows given the tree's area | 53,848 | 0 | 10 |
| one row outside the case moved, on a shared polygon | 1 | 1 | 0 |
| one row in the case left at the polygon's area | 1 | 0 | 0 |
| one mark swapped | 1 | 1 | 0 |
| another trait moved on a row in the case | 0 | 1 | 0 |
| one row gone | 1 | 0 | 0 |
| gauge 08LE020 at the frame's area | 1 | 0 | 1 |

The frame's 10 are its five gauges, each wrong in its area and in its mark.

## What the review loop kept finding (2026-12-25)

Restating one rule in help, schema notes, NEWS, decision notes and research, each copy tended to drop one of its conditions or its missing-value case: 13 findings of that kind over three rounds in crate#98, and more in the rounds here. What ended it was listing every statement of the rule and checking each for all its conditions.

Open beside this work: PR #337 conflicts with main; if it merges first, its inputs cache is keyed on the flow readers' files this branch edits. The discharge schemas say runoff depth is over the segment's upstream area, untrue on these rows for routed PCIC until #374.
