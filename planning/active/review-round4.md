# Code-check round 4 (#209, #199)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of the H3s under `## Mechanisms` read, table rows skipped: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things" (10 of 14; "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice" not read past their index lines). No heading under `## Rules that stand alone` read in full.
- code-check-r.md, by heading (3): "`match()` treats NA as a matchable VALUE, so two unknowns join to each other" (the `%in%` in `both_none()`), "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are" (`cell_adj()`), "`identical(-0, 0)` is TRUE in R, and the two still digest differently" (0 + 0·p on a negative p); the other headings (about 160) not read.
- code-check-spatial.md, code-check-shell.md: no heading read (round 3's fixes use no tool those files cover beyond what round 3 read).

Also run, outside the repo tree (a scratch script that sources `scripts/wb_zone_candidates_lib.R` read-only, writes nothing under the repo): 200 random zone grids with NA cells, two zero-coefficient zones and one zone absent from `coef`, through the script's own `cell_adj()`, `zc_step_pairs()` and the new `both_none()`/`n_none` lines. `n_none == pr$n_equal` on all 200, so the new count lives in the same pair universe as `zc_step_pairs()` (both non-NA, different zones, horizontal and vertical edges) and is a subset of the equal-adjustment pairs by construction (a zone with a = b = 0 or with no row gives an adjustment of exactly 0; a NA coefficient stops in `zc_step_pairs()` before `n_none` runs). Read `fits.rds$wb$coef` of the shipped fit on this machine: 29 zones, exactly 9 with a = b = 0, and they are the 9 pooled zones (02 04 05 06 09 11 12 16 17). Recomputed the isoline medians from the report's own table: 64 lines read, 1 starred; median |shipped| of the printed values 105, |raw| 59.5 and |isoline| 42.5 from rounded values, consistent with the report's 60 and 43 from unrounded ones.

## Findings

- **[severity: fragile]** GitHub issue bodies of #199 (its "The trait regression does not enter" bullet: "from the province run's DEM, WALLY's definitions") and #178 (its "Candidate adjustment … Done" sub-bullet: "With WALLY's slope and solar exposure added") — the same overclaim round 3's finding 1 fixed in `research/monthly_error.md:35` and `research/wally.md:55`, left in the two issue bodies. `zc_terrain()` (scripts/wb_zone_candidates_lib.R:48–59) computes the hillshade with no cast shadows, where WALLY's report defines its solar exposure "with shadows" (planning/active/findings.md:70), and on the 30″ mean-elevation grid; the rule header (scripts/wb_zone_candidates_rule.R:62–67) disclaims both. The research files now say so; the issue bodies, which the next session reads as the spec (#199 is read by #263's work), still state an unqualified definition match. Not in the diff, but a copy of the fact round 3's fix 3 changed. Suggested: "(slope and solar exposure by WALLY's definitions, from the province run's 30″ DEM, with no cast shadows)", as `research/wally.md:55` now reads.
  - **Rule:** none

No defect inside round 3's three fixes.

## Enumeration: 26 items, failing: 2 (one finding)

Round 3's fixes added no `stop`/`stopifnot` guard; the guard counts are unchanged (script 40, lib 18, rule 11), and the script's guard line numbers through 449 are those round 3 listed (the four inserted lines sit at 483–486). The items below are every count, sentence and comment the fixes added or changed, and every copy of a fact they changed, in tracked text and in the issue bodies.

Code (4):
1. scripts/wb_zone_candidates.R:483–486 `adj_z`, `both_none()`, `n_none`. NA cells excluded on both sides; pair universe equal to `zc_step_pairs()`'s; subset of `n_equal` by construction (toy: equal on 200 grids). A NA coefficient cannot reach it (stops at line 481 via `zc_step_pairs()`'s NA guard). `%in%` with a NA in `adj_z` cannot match because `x` is guarded non-NA in the same `&`. ✓
2. :550 comment "the shipped method floors a watershed's value, not a cell's" against R/wet_wb_adjust.R:3–5, 28 (`pmax(adj, 0)` on the watershed value; "cells stay signed") and scripts/wb_output.R:63 (floors the upstream mean). ✓
3. :624 Step-pairs template: prints `nrow(pr$pairs)`, `pr$n_equal`, `n_none`; "of them" holds since n_none ⊆ n_equal. ✓
4. :669 Strips template: "Raw is P - AET (cfu)" = `raw_m` (:549, `p_yr - aet_cfu`); "shipped is raw plus the shipped adjustment, cell by cell and unfloored" = `bal_m <- raw_m + ship_m`, `ship_m` = a_k + b_k·p per cell from `fits$wb$coef` (the indicator form of the fit's Σ a_k z_k + b_k zp_k). ✓

Report data/checks/wb_zone_candidates_20260717.txt (6):
5. line 5 "Code commit db2992e5 (the last commit to R, scripts, data-raw, DESCRIPTION)": `git log -1 -- R scripts data-raw DESCRIPTION` at HEAD is db2992e5. ✓
6. line 31 "21739 … 1150 more … 1150 of them between two zones that both carry no adjustment": computed (n_none), subset of n_equal; equality consistent with fits.rds (no two adjusted zones share a coefficient pair). ✓
7. line 54 Strips sentence ✓ (item 4).
8. lines 56–121 band table: in the round-3 rerun diff only the shipped column moved; isoline, raw and the counts are unchanged, as unflooring predicts. The moved values are where a = −344…−1522 zones (24, 22, 19, 20, 29) make raw + adjustment negative. Not recomputable here (layers.tif is not on this machine); accepted as the report. ✓
9. line 123 "Over the 64 lines read: … shipped 105 mm": 64 unstarred rows; median |shipped| of the printed values 105. ✓
10. "a second run at that commit rewrote it byte for byte, both logged" (the brief; CLAUDE.md "byte-identical on a rerun"): logs on the other machine; accepted, not checkable here.

Tracked prose (12):
11. research/monthly_error.md:35 "WALLY's two traits by its report's definitions, computed on the 30″ grid, where slope is that of a surface about 1 km across, and with no cast shadows": slope 100·tan(slope) = % rise over run, hillshade azimuth 180 altitude 45 (zc_terrain), departures named (30″ mean-elevation grid, R/wet_dem_glo90.R:48 `method = "average"`; terra::shade casts no shadows). Numbers +4.1, −11.6 to +15.5, 40.4 → 34.5 = report line 46. ✓
12. research/wally.md:55 "by WALLY's definitions (computed on the province run's 30″ DEM, with no cast shadows)" ✓; numbers ✓.
13. research/wally.md:3 "WALLY's two DEM traits … did not enter": names the traits, claims no definition match. ✓ (loose, as round 3 noted)
14. research/monthly_error.md:11 "with slope and solar exposure added it is still undecided" ✓.
15. research/water_balance_method.md:599 "check B with slope and solar exposure added stays undecided" ✓.
16. planning/active/findings.md:94 "105 mm the shipped balance unfloored per cell (103 mm floored, before code-check round 3)": 105 = report line 123; 103 = the pre-fix report (round-3 diff). ✓
17. planning/active/findings.md:93 "1,150 with equal ones (both zones pooled with none)": the 9 zero-coefficient zones are exactly fits.rds's 9 pooled zones. ✓
18. planning/active/findings.md:70–71 (WALLY's definition with shadows; 30″ mean-elevation slope) ✓, consistent with 11 and 12.
19. planning/active/findings.md:92 "3,962 mask cells filled for slope and solar" = report line 23. ✓
20. planning/active/task_plan.md:78 "(9 of 29 zones are pooled with none)" ✓ (fits.rds).
21. NEWS.md:3 "the trait check with slope and solar exposure added stays undecided"; no isoline or step-pair figure. ✓
22. CLAUDE.md:43 "slope and solar exposure from the DEM added reads 'traits explain'" (the entry condition) ✓; "byte-identical on a rerun" accepted (item 10).

Issue bodies, not tracked (4):
23. #44 "the shipped balance (raw plus the adjustment, cell by cell) 105 mm"; isolines 43, raw 60 ✓.
24. **#199 "(from the province run's DEM, WALLY's definitions)" ✗** (finding).
25. **#178 "With WALLY's slope and solar exposure added" ✗ loose** (finding; the wording round 3 called loose in wally.md:55, which the fix reworded).
26. #263 "check B with slope and solar exposure added stays undecided" ✓.

## Round 3's enumeration, spot-checked against the current tree (16)

- Guard 2/3 `held_md5` (:51–61): `git show` status, md5 compare, called for the rule at 5c9b0174 and the small-basin rule at 9f5a0da5. ✓
- Guard 6 (:75): porcelain over code paths and data/checks, no smoke-test exemption. ✓
- Guard 18 (:175): iso sample key against the rule's. ✓
- Guard 19 (:181): `compareGeom(lay, hz, dem)`. ✓
- Guard 20 (:186–190): DEM NA-mismatch count with no `na.rm`, finite max ≤ 1e-3. ✓ (R2's fix holds)
- Guard 21 (:192–198): zone raster `xor`/`!=` count. ✓
- Guard 26 (:345), 28 (:363–369, compares `up`, one row per gauge), 31 (:380–384). ✓
- Guards 34–37 (:421–428): cv_ok, no NA in d, 84 small and registered medians, glacier range. ✓
- Guard 39 (:440–445): parity 3 against exactly one `^full ` line. ✓
- Lib `zc_step_pairs` NA guard on a zoned pair (lib :117). ✓
- Rule `zc_band_read` refuses NA and unequal lengths (rule :202–206). ✓
- Guard counts 40 / 18 / 11. ✓
- Claim "No change to the package's functions": no R/ or DESCRIPTION in `git diff 109f78eb...HEAD`. ✓
- Claim scripts/discharge_publish_own.R:40–41 comment: no `zc_`/`wb_zone` hit in segment_output.R, wb_output.R, segment_daily_output.R. ✓
- Claim pooled-zone line (report line 41) against fits.rds `$wb$pooled`. ✓
- Claim baseline 30.72 / 17.62 / 40.41 / +14.3 and B′ line (report 27, 46) against NEWS.md, research/monthly_error.md, research/water_balance_method.md. ✓

All hold.

index, diff and changed files read from file
