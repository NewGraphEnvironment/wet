# Plan review for #209 (backlog move 16: zone adjustment candidates under one registered rule)

Blockers raised: 0
Owner forks: 2

Run at the park, 2026-11-28, by a Plan agent reading the plan against #209, its four members and the code at 109f78eb, before the baseline was committed. It ran nothing and edited nothing. Each finding was probed before it was folded in or declined; the probe is named with the verdict. Its overall reading: the plan's central claim holds (both candidates can be scored without touching a hashed file or `scripts/wb_province.R`), and what was missing was proof of the candidate scores themselves and several choices left for the builder to invent.

## Findings

1. **Acceptance: parities 1 and 2 prove the hard path only.** Neither exercises the function that replaces the zone columns nor any soft share, so a `zp<k>` left hard, an old column left beside the new, or shares that do not sum to 1 would pass both; and `scripts/wb_province.R`'s line that builds layers for the zones present in a crop would, copied, drop a soft share that belongs to a zone just outside it. **Folded.** Probe: the line is `zones <- sort(unique(stats::na.omit(terra::values(lay[["zone"]], mat = FALSE))))`, zones present in the crop only. Phase 3 gains three assertions before any score, the per-group layers are built for every zone with any weight in the crop, and rasters are written as 8-byte floats.
2. **Gap: the nested trait scoring could be built more than one way.** Inner folds, a held-out value floored to 0 under a log, the standardization, the corrected value, the trait set and a proof of holding out were unstated; whether the ship test reads the median alone is the owner's. **Folded; the last is open decision 3.** Probe: `data/checks/wb_validation_20260717.txt` line 9 reports leave-one-out flooring 1 prediction, and `scripts/wb_term_diagnose.R` floors a log's argument at 1 mm (`lerr()`). The rule's four steps now fix each choice, and `zc_nested()` has a test that a fold's observations do not move its own predictions.
3. **Gap: slope and solar exposure were not defined tightly enough for a registered check.** `terra::shade()` takes slope and aspect in radians and the sun's angles in degrees; degrees passed for radians give a plausible wrong layer that parity 3, on the seven old traits, cannot see. **Folded.** The exact calls are in the rule, `zc_terrain()` is tested on a made-up plane, and every sampled layer is asserted non-NA exactly on the mask.
4. **Gap: "by `parse()`" did not say which statements.** The needed assignments are spread over three sections of `scripts/wb_small_basin.R`; some of what check B needs is not an assignment and cannot be selected; the glacier cache directory is hard-coded; and the functions close over globals, so the environment's parent matters. Also: only that script's header and rule file were registered at 9f5a0da, its code came after. **Folded.** Probe: read against the script (`d$arid` is assigned in section A, `gl_dir` is `file.path("data", "wb_small_basin")`, `score_b()` calls `set.seed(seed)` itself). Phase 3 lists the targets, asserts each found once, names the environment's parent, and the wording about what was registered is corrected.
5. **Assumption, the owner's: as drafted, blending can pass with no measured improvement anywhere.** The step test passes by construction, and #47's gate allows almost the same margin as the headwater test, so a width 0.9 points worse on headwater gauges, worse on nested and worse under 100 km² would open a refit. **Open decision 2.** Probe: `scripts/wb_gate_rule.R`, `gate_margin_pts <- 1.0`, its margin arm keeps an adjustment up to 1.0 point worse than raw (30.69 %), against the plan's 1.0 point over 30.72 %. The reviewer's by-construction percentages are its arithmetic from the formula, not a measurement, and the decision says so.
6. **Gap: the step measurement left things to invent.** The cell formula, pairs between two zones with no adjustment, a shipped statistic of 0, which isoline layer and how it is read; and the isoline surface cannot differ between neighbouring 30″ cells, so that comparison could not answer #44's question. **Folded.** Probe: `data/checks/wb_validation_20260717.txt` line 6 lists 9 pooled zones under variant `none`; `scripts/runoff_products_compare.R` names the layers `iso_tin`, `iso_idw`, `iso_flat`. The rule fixes the formula and the pair set, and the isolines are compared over 10 km strips either side of a line.
7. **Ordering: the second run would be refused by the script's own clean-tree guard**, since the first run leaves an untracked report under `data/checks`. **Folded.** Phase 4 commits the report, then reruns and takes `git diff --exit-code`.
8. **Acceptance: "the shipped fit is untouched" did not cover the run key or Phase 1's key.** An edit to a file in `scripts/wb_province.R`'s `code_files` or `scripts/wb_term_diagnose.R`'s `pcic_code` would change them unseen. **Folded.** The diff check names all three lists.
9. **Gap: `cal$raw` was never set.** `scripts/wb_cv_lib.R` leaves it to the caller. **Folded.** The script sets it for cfu and asserts it equals the stored one; `zc_frame()` returns a copy and never changes `cal`.
10. **Gap: how the work moves between machines was not said**, and "no phase needs both" was untrue of Phase 4; the copied isoline surface was pinned only by its raw file's md5. **Folded.** Probe: the tracked report's line 17 gives the isoline sample key 5176108a9b, which `scripts/runoff_products_compare.R` makes from the surface's md5, two R files' md5s and `sample_version`. "Where it runs" gains the hand-over, and the script recomputes that key.
11. **Ordering: open decision 1's "measure first" alternative had no path**, since nothing can measure before the rule exists. **Folded: the alternative is dropped.**
12. **Scope, three choices sat in prose.** Closing #199 and #44 even when a candidate passes; "this rule's verdict is the acceptance" of the later refit; an exported function that stays if blending fails. **Folded, none left for the owner:** nothing undelivered is closed (a passing candidate's issue stays open); how the refit is accepted is left to the ship issue's gate; and there is no export, the function lives in the script's lib. The deferral of the refit itself the reviewer found defensible under `planning/backlog.md`'s header rule and the umbrella's own paragraph.
13. **Gap, Phase 1.** Nothing showed the options took effect; the diagnose file is overwritten in place; the preflight did not count the fwapg table the report reads. **Folded.** Probe: `scripts/wb_term_diagnose.R` writes `diagnose_<release>.rds` with no copy, and reads `whse_basemapping.fwa_stream_networks_discharge`.
14. **Gap: the distance call left three arguments to chance, and 29 province-wide distance layers is the slow step.** **Folded, with one caution.** Probe: the installed terra is 1.9.50; the generic's own formals are `x, y, ...`, so the plan tells the builder to read `?terra::distance` for the argument names instead of naming them, to fix unit and method, and to cap the search. Distances are centre to centre, which open decision 1 now says.
15. **Gap: Phase 5 missed two sentences**: `research/wally.md` says #199 scores "a per-zone regression", and `research/monthly_error.md` says slope and solar exposure "were not tested". **Folded.**

Turned up nothing: the public-repository check (no host, private path or other repository's issue number in the plan or the findings); parity 2 is achievable (one mask, so cover is unchanged); the soft shares are well defined on the mask; #226's command does what it asks and uses the request log correctly; no ask in #199, #44, #178 or #226 is left neither done nor declined.

## Files the plan names

data/checks/wb_term_diagnose_20260717.txt
data/checks/wb_small_basin_20260717.txt
data/checks/wb_validation_20260717.txt
data/checks/runoff_products_compare_20260717.txt
data/checks/wb_zone_candidates_20260717.txt
scripts/wb_term_diagnose.R
scripts/wb_small_basin.R
scripts/wb_small_basin_rule.R
scripts/wb_cv_lib.R
scripts/wb_fit_lib.R
scripts/wb_score_md5.R
scripts/wb_validate.R
scripts/wb_gate_rule.R
scripts/wb_province.R
scripts/wb_fit_accept.R
scripts/runoff_products_compare.R
scripts/wb_zone_candidates.R
scripts/wb_zone_candidates_rule.R
scripts/wb_zone_candidates_lib.R
scripts/discharge_publish_own.R
scripts/segment_output.R
scripts/wb_output.R
scripts/segment_daily_output.R
R/wet_wb_fit.R
R/wet_wb_adjust.R
R/wet_wb_raw.R
R/wet_ws_sample.R
R/wet_ws_fetch.R
R/wet_upstream_means.R
R/wet_upstream_sums.R
R/wet_flow_validate.R
R/wet_pcic_url.R
R/wet_pcic_fetch.R
tests/testthat/test-wb_small_basin_rule.R
tests/testthat/test-wb_zone_candidates_rule.R
tests/testthat/test-wb_zone_candidates_lib.R
research/monthly_error.md
research/water_balance_method.md
research/wally.md
CLAUDE.md
NEWS.md
