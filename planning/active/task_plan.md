# Task: Backlog move 47: The catchment tree's manifest and catalogue checks exported, and segment area on double-line rivers (#366)

**If we do it:** a reader outside wet can name the catchment tree's manifest and check its parts through exported functions, so a change inside wet cannot break it unannounced; and the segments that take an upstream area from a polygon coded downstream of them are counted province-wide, with the owner deciding how they take their area in both trees that read the watershed lookup. **If we never do:** an outside script keeps reaching three internals through `wet:::`, and those segments keep an area, and where the balance is the source a flow, taken from downstream of them, with nothing saying so.

Members: #363 (batch 59), #364 (batch 60). One phase per batch, one PR.

## Decided at the gate

No gate ran in this pane: these are mechanism, decided while planning on 2026-12-22 and corrected by the Plan review (`review-plan.md`). The owner's forks are under "Decided by the owner", below.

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

## Decided by the owner

Answered at the plan gate on 2026-12-22, in the issue body.

1. **How other projects ask wet for its published data, and check the files: (a), by name.** `wet_catalog()` takes the name of a tree ("discharge", "air_temperature", "catchment"), and wet's own check that the files are intact is exported. Nothing that works today breaks.
2. **The segments whose published area is measured further down the river: (a), they get the stream network's own area,** for these segments only. The rule is decided here and built by the two issues decision 3 files.
3. **When the published tables change: (a), later, as two moves of their own,** one for the catchment traits and one for the flow tables. This move ships the count, the documentation and the functions; published numbers stay as they are.
4. **The water temperature baseline's gauges: (a), no.** The baseline and its scores stand, and the seven sites (five gauges, two loggers) are listed as a known exception.

## Phase 1: Batch 59, the catalogue's names and checks (#363)

Decision 1 is (a); the boxes for (b) and (c) alone are taken out.

- [x] Before building: the backlog's members re-check for batch 59, as /planning-init step 4 gives it
- [x] Failing tests first in `tests/testthat/test-wet_catalog.R`: each `tree` (`"discharge"`, `"air_temperature"`, `"catchment"`) reads its own option (`wet.catalog_url`, `wet.air_catalog_url`, `wet.traits_catalog_url`), then its published URL (the fetch mocked); an unknown tree is refused; only where the caller names `tree`, a `manifest` given with it is refused, and so is a manifest whose `id` is another tree's
- [x] Tests that nothing moved: `manifest` stays the first argument; `wet_catalog()` and `wet_catalog(path)` read any tree's manifest as today, the option's included; the `manifest` attribute is still the exact URL, which two scripts compare
- [x] `R/wet_catalog.R`: the `tree` argument, through one lookup of tree to option, URL and ID. It is a function in that file, evaluated when called: a top-level list would read constants from files that load later. The constants stay, so a script using `wet:::` keeps running
- [x] `R/wet_segment_traits.R` and `R/wet_air_daily.R` take their default catalogue through it, their options unchanged
- [x] Export `wet_catalog_verify()` and `wet_catalog_digest()`: the diff on the two functions is roxygen and `@export` alone. One help page (`man/wet_catalog_verify.Rd`) with an example that runs offline on a tree in a temporary directory, saying what `ok` and `reason` mean for a URL and a file, that verify checks only the rows it is given, that an ETag is the md5 only for a file uploaded in one part, and that the digest covers the parts, not the receipt or the fit
- [x] `?wet_catalog` says three trees are published, not two; `?wet_db_load`'s example no longer types the catchment tree's URL
- [x] `devtools::document()`, `_pkgdown.yml` reference index, `pkgdown::check_pkgdown()`; no lint added against `origin/main`
- [x] Smoke test: the live digests of all three trees equal the ones the tracked reports name
- [x] The two code-list tests (`test-segment_traits_lib.R`, `test-air_publish_lib.R`) still pass

## Phase 2: Batch 60, the count (#364)

- [x] Before building: the backlog's members re-check for batch 60, as /planning-init step 4 gives it
- [x] List every reader of the lookup in `findings.md`: from a search for its name, and from a search for scripts that take `watershed_feature_id` from the snap's output (`scripts/temp_baseline_traits.R` among them). For each, what the rule would change there, and whether the report counts it
- [x] `scripts/segment_lut_area_lib.R` with tests first (`tests/testthat/test-segment_lut_area_lib.R`), on a made-up line: the class of a segment (same code, polygon downstream, polygon upstream, off its line, no polygon, no code), the gap, the falls along a line, and the flow at the tree's area
- [x] `scripts/segment_lut_area.R` → `data/checks/segment_lut_area.txt`, inputs under `WET_DATA_ROOT`: segments, km, polygons and groups in the case; the gap by kind of segment and by basin size, at 1, 5, 10, 25, 50 and 100 %; the same for segments whose codes match, as the control; the off-line count
- [x] What #364 asks for: the places a line's area falls by more than 1 % going downstream, as published, with the tree's area on the case, and with the tree's area throughout, the Bulkley's line (360873822) named
- [x] How the tree came by its area on the case: own-code polygons, a polygon moved up its line, or a share by length (an estimate), as far as the database says; what it does not say is stated
- [x] The readers: every frame gauge, placed logger site and accepted snap (calibration and test stations) in the case, by name with both areas; the segments publishing the balance, those with neither source, and the picks that would change
- [x] Held to sources apart from it: the fork's published count reproduced (71,402 = 53,848 on their own line and 17,554 off it); the lookup's polygon equal to the published `watershed_feature_id` on every row; the five Bulkley segments and logger NHG_01FW022 as #364 has them
- [x] A deliberate break turns a check red (the class read the other way round); a second run is byte-identical
- [x] Decision 2's numbers compared with the report's: if one moves by more than 1 %, it goes back to the owner before Phase 3

Database reads run as parallel shards by watershed group, four at most, and the published parts beside them; the probe took under a minute for each.

## Phase 3: What it means, written where readers look

- [x] `research/catchment_traits_segments.md`: what area a segment in the case carries, the count, the owner's rule, and that a running maximum taken downstream spreads the wrong values; the `log_area` row, the sentence on a segment partway up a polygon, and "The alternative not taken" (which refuses an area from the tree) revised to agree with the owner's answer; the limits of the tree's area
- [x] `research/discharge_publish.md`: the same for the balance's flow and routed `runoff_mm`, with the count of published picks
- [x] `?wet_segment_traits`: `log_area`, the means and the covers are the polygon's, when that is not the segment's own, and that `"own"` means the segment's own line, not its own polygon (in `R/`, not in the lib's comment, which would stale both trees)
- [x] `?wet_segment_monthly` and `?wet_segment_daily`: where the balance's flow, and `runoff_mm` where it is given, rest on such a polygon
- [x] `CLAUDE.md`, wet's own part above the generated conventions: the main-flow case, the new script and report, and the exported functions; an issue at its source for the shared rule, which names side channels only; `research/README.md`'s rows where their wording moved
- [x] #364's title and body say what the count found (not only river segments); #363's says what was exported
- [x] If 2 is (a) and 3 is (a): file one issue for the catchment tree and one for the flow tables, each naming move 47 and placed nowhere in `planning/backlog.md`, with the rule, the reruns from the two searches the move names, and the province run it needs, first confirming where that run is held; the catchment tree's also names the gauges its station check will meet. If 2 is unanswered: one issue with the count and the open question. If 2 is (b): none
- [x] Comment on the fork's open lookup issue with the count, the Bulkley example and the split of its 71,402
- [x] The umbrellas of moves 44 (#341) and 45 (#342) say what this count settles for them
- [x] Tell the project whose script uses the three internals what replaces them, by an issue in its repository

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the exports by a diff that is roxygen and `@export` alone and by tests that ran red first; the count by the fork's own figure, the published parts and the named segments; the documentation by each number read from the report. The PR body carries `Bump: minor` where functions are exported. Test files run in parallel groups, the whole suite once before the PR.
