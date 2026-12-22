# Task: Backlog move 47: The catchment tree's manifest and catalogue checks exported, and segment area on double-line rivers (#366)

**If we do it:** a reader outside wet can name the catchment tree's manifest and check its parts through exported functions, so a change inside wet cannot break it unannounced; and the segments that take an upstream area from a polygon coded downstream of them are counted province-wide, with the owner deciding how they take their area in both trees that read the watershed lookup. **If we never do:** an outside script keeps reaching three internals through `wet:::`, and those segments keep an area, and where the balance is the source a flow, taken from downstream of them, with nothing saying so.

Members: #363 (batch 59), #364 (batch 60). One phase per batch, one PR.

## Decided at the gate

No gate ran in this pane: these are mechanism, decided while planning on 2026-12-22 and corrected by the Plan review (`review-plan.md`). The owner's forks are under `## Open decisions`.

- **The case is defined by codes, not by river width.** A segment is in it when it is on its polygon's own line (`routed_own_line_sql`) and the polygon's local code is not the segment's own. #364 found it on double-line rivers; province-wide it also holds single-line, lake and wetland segments (`findings.md`).
- **The comparison area is the main-flow tree's `upstream_area_ha`,** already in the database. Summing polygons by the segment's own codes was tried and is not offered as a rule: where no polygon carries the segment's code the sum can be zero (444 of the 1,434 Skeena segments in the case).
- **A new script and lib, not an edit to `scripts/segment_traits_lib.R`,** whose every edit stales the catchment and the air trees.
- **The measuring script reads live builds,** each verified against its manifest before and after the read, and names their digests, the fwapg commit and the frame (`df0de9be8a`, the tracked one; the published tree was checked on the frame before it).
- **`wet_catalog_files()` stays internal:** #363 does not ask for it.
- **Off-line segments are outside the case:** the lookup gives them another line's polygon and `trait_status` already says `other_line`. The report counts them on a line of their own.
- **The export edit waits for each tree's next BUILD and reruns none.** Both trees already need a BUILD before another upload, since files in their code lists changed after the live builds, so the edit adds nothing.
- **No new issue on the fwapg fork.** Its open issue on the lookup already records the same 71,402 segments; the build adds this count to it as a comment.
- **The station snap, the stations file and the fit are not touched.** Eleven accepted calibration gauges are in the case (07FD004 by 6.3 %); move 44's batch 56 decides the snap's rule, and reads this count.
- **If decision 3 is answered (b) or (c), Phases 2 and 3 are planned again before Phase 3 starts,** since the documentation would describe numbers the rebuild then changes.
- **The Postgres and `R/` chains named in the issue are not rerun here:** the donor cache is built by move 44 and the flow chain by batch 52's own gate.

## Open decisions

1. **How should other projects ask wet for its catchment and air temperature data, and check the files are intact?** Today they reach into wet's private code, which can change without warning. Another project's script already does.
   - (a) Recommended: by name. They ask wet for the "catchment", "air temperature" or "discharge" data, and use wet's own check that the files are intact. Nothing that works today breaks. Once others rely on it, removing it needs a warning period.
   - (b) by published web address. wet makes the addresses and the same check public. The same promise, with more names to keep.
   - (c) not at all. wet says these parts are private; the other project's script can break when wet changes. Opening them later stays possible.
   If not answered: the build does (a).
2. **Some stream segments are published with an upstream area measured further down the river. Should they get the stream network's own area instead?** It is 53,833 segments (1.2 % of main-flow segments). 37,102 are more than 5 % off and 7,415 are more than double. 20,497 of them publish a flow worked out from that area. Adding up watersheds by each segment's own code was tried and does not work.
   - (a) Recommended: yes, for these segments only. Places where a river's area shrinks going downstream drop from 4,053 to 1,773, and to none on the upper Bulkley. About 600 segments would switch from wet's flow to PCIC's. The area would then come from a different source than the other traits on the same row. It can be undone freely until it is published, and by another rebuild after that.
   - (b) no. Published numbers stay as they are, and wet's help and research files say which segments are affected and how far off they are. Nearly all of them read too high.
   If not answered: no published number changes; the build documents it as (b) and files one issue that keeps (a) open with the count.
3. **If 2 is (a): when do the published tables change?** Each table is overwritten when it is rebuilt, and the version before is not kept online.
   - (a) Recommended: later, as two moves of their own, one for the catchment traits and one for the flow tables. This move ships the count, the documentation and the functions. Published numbers stay as they are until those run.
   - (b) the catchment traits now, the flow tables later. The traits change for readers once uploaded, and undoing that takes another rebuild. The air temperature data is probably rebuilt too, as it shares code.
   - (c) both now. Flows change for readers at once, every article and figure that uses them is redone, and it waits for move 25 to merge. Undoing it takes another rebuild, and whether the last flow version can be rebuilt exactly has not been confirmed.
   If not answered: the build does (a).
4. **If 2 is (a): should the water temperature baseline's gauges take the new area too?** Five of its 209 gauges are on such segments and would change by at most 0.2 %. Two of the 44 logger sites are too, one by 5 %. Moves 44 and 45 wait on this answer.
   - (a) Recommended: no. The baseline and its scores stand, and the seven sites are listed as a known exception. It can be revisited at any time.
   - (b) yes. The baseline and the logger scores are all run again, and the logger rule fixed before scoring has to be amended, with the date. The old scores stay in the history.
   If not answered: the build does (a).

## Phase 1: Batch 59, the catalogue's names and checks (#363)

Each box names the answers to decision 1 it applies to; with none named it applies to all.

- [ ] Before building: the backlog's members re-check for batch 59, as /planning-init step 4 gives it
- [ ] (a) Failing tests first in `tests/testthat/test-wet_catalog.R`: each `tree` (`"discharge"`, `"air_temperature"`, `"catchment"`) reads its own option (`wet.catalog_url`, `wet.air_catalog_url`, `wet.traits_catalog_url`), then its published URL (the fetch mocked); an unknown tree is refused; only where the caller names `tree`, a `manifest` given with it is refused, and so is a manifest whose `id` is another tree's
- [ ] (a) Tests that nothing moved: `manifest` stays the first argument; `wet_catalog()` and `wet_catalog(path)` read any tree's manifest as today, the option's included; the `manifest` attribute is still the exact URL, which two scripts compare
- [ ] (a) `R/wet_catalog.R`: the `tree` argument, through one lookup of tree to option, URL and ID. It is a function in that file, evaluated when called: a top-level list would read constants from files that load later. The constants stay, so a script using `wet:::` keeps running
- [ ] (a) `R/wet_segment_traits.R` and `R/wet_air_daily.R` take their default catalogue through it, their options unchanged
- [ ] (b) Export the two URL constants with a help page
- [ ] (a, b) Export `wet_catalog_verify()` and `wet_catalog_digest()`: the diff on the two functions is roxygen and `@export` alone. One help page (`man/wet_catalog_verify.Rd`) with an example that runs offline on a tree in a temporary directory, saying what `ok` and `reason` mean for a URL and a file, that verify checks only the rows it is given, that an ETag is the md5 only for a file uploaded in one part, and that the digest covers the parts, not the receipt or the fit
- [ ] (c) The help of `wet_catalog()` says the three stay internal
- [ ] `?wet_catalog` says three trees are published, not two; (a, b) `?wet_db_load`'s example no longer types the catchment tree's URL
- [ ] `devtools::document()`, `_pkgdown.yml` reference index, `pkgdown::check_pkgdown()`; no lint added against `origin/main`
- [ ] Smoke test: the live digests of all three trees equal the ones the tracked reports name
- [ ] The two code-list tests (`test-segment_traits_lib.R`, `test-air_publish_lib.R`) still pass

## Phase 2: Batch 60, the count (#364)

- [ ] Before building: the backlog's members re-check for batch 60, as /planning-init step 4 gives it
- [ ] List every reader of the lookup in `findings.md`: from a search for its name, and from a search for scripts that take `watershed_feature_id` from the snap's output (`scripts/temp_baseline_traits.R` among them). For each, what the rule would change there, and whether the report counts it
- [ ] `scripts/segment_lut_area_lib.R` with tests first (`tests/testthat/test-segment_lut_area_lib.R`), on a made-up line: the class of a segment (same code, polygon downstream, polygon upstream, off its line, no polygon, no code), the gap, the falls along a line, and the flow at the tree's area
- [ ] `scripts/segment_lut_area.R` → `data/checks/segment_lut_area.txt`, inputs under `WET_DATA_ROOT`: segments, km, polygons and groups in the case; the gap by kind of segment and by basin size, at 1, 5, 10, 25, 50 and 100 %; the same for segments whose codes match, as the control; the off-line count
- [ ] What #364 asks for: the places a line's area falls by more than 1 % going downstream, as published, with the tree's area on the case, and with the tree's area throughout, the Bulkley's line (360873822) named
- [ ] How the tree came by its area on the case: own-code polygons, a polygon moved up its line, or a share by length (an estimate), as far as the database says; what it does not say is stated
- [ ] The readers: every frame gauge, placed logger site and accepted snap (calibration and test stations) in the case, by name with both areas; the segments publishing the balance, those with neither source, and the picks that would change
- [ ] Held to sources apart from it: the fork's published count reproduced (71,402 = 53,848 on their own line and 17,554 off it); the lookup's polygon equal to the published `watershed_feature_id` on every row; the five Bulkley segments and logger NHG_01FW022 as #364 has them
- [ ] A deliberate break turns a check red (the class read the other way round); a second run is byte-identical
- [ ] Decision 2's numbers compared with the report's: if one moves by more than 1 %, it goes back to the owner before Phase 3

Database reads run as parallel shards by watershed group, four at most, and the published parts beside them; the probe took under a minute for each.

## Phase 3: What it means, written where readers look

- [ ] `research/catchment_traits_segments.md`: what area a segment in the case carries, the count, the owner's rule, and that a running maximum taken downstream spreads the wrong values; the `log_area` row, the sentence on a segment partway up a polygon, and "The alternative not taken" (which refuses an area from the tree) revised to agree with the owner's answer; the limits of the tree's area
- [ ] `research/discharge_publish.md`: the same for the balance's flow and routed `runoff_mm`, with the count of published picks
- [ ] `?wet_segment_traits`: `log_area`, the means and the covers are the polygon's, when that is not the segment's own, and that `"own"` means the segment's own line, not its own polygon (in `R/`, not in the lib's comment, which would stale both trees)
- [ ] `?wet_segment_monthly` and `?wet_segment_daily`: where the balance's flow, and `runoff_mm` where it is given, rest on such a polygon
- [ ] `CLAUDE.md`, wet's own part above the generated conventions: the main-flow case, the new script and report, and the exported functions; an issue at its source for the shared rule, which names side channels only; `research/README.md`'s rows where their wording moved
- [ ] #364's title and body say what the count found (not only river segments); #363's says what was exported
- [ ] If 2 is (a) and 3 is (a): file one issue for the catchment tree and one for the flow tables, each naming move 47 and placed nowhere in `planning/backlog.md`, with the rule, the reruns from the two searches the move names, and the province run it needs, first confirming where that run is held; the catchment tree's also names the gauges its station check will meet. If 2 is unanswered: one issue with the count and the open question. If 2 is (b): none
- [ ] Comment on the fork's open lookup issue with the count, the Bulkley example and the split of its 71,402
- [ ] The umbrellas of moves 44 (#341) and 45 (#342) say what this count settles for them
- [ ] Tell the project whose script uses the three internals what replaces them, by an issue in its repository

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the exports by a diff that is roxygen and `@export` alone and by tests that ran red first; the count by the fork's own figure, the published parts and the named segments; the documentation by each number read from the report. The PR body carries `Bump: minor` where functions are exported. Test files run in parallel groups, the whole suite once before the PR.
