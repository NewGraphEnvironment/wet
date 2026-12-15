# Code check, round 1 (#291)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Rules that stand alone and Security: index only.
- code-check-r.md: read 4 headings ("Numeric routines that err at their edge, and `round()`"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "A `data-raw/` script must load the source tree, not the installed package"); 132 not read.
- code-check-shell.md: 0 headings read, 77 not read (no shell in the diff).
- code-check-spatial.md: 0 headings read, 101 not read (no spatial code in the diff).

## The token: what `basename(key_dir)` covers against what the guarded code reads

`key_dir` is `wb_key_dir()`: the one directory under `data/wb` holding `upstream/_complete`. The token is that directory's name, the province run's key as made by `scripts/wb_province.R`; nothing recomputes it from the directory's contents.

| input the guarded values (`got` in wb_small_basin.R; `base$b_dry`, `base$b24`, `mae(g$obs, g$cv)` in wb_gauge_diversion.R) depend on | covered by the token? | what else holds it | if it differs |
|---|---|---|---|
| the province run's upstream means and zone shares (`<key>/upstream/`, through `cal`) | yes, by name only | nothing recomputes the key from the contents | values move, check stops |
| the HYDAT release (`WET_HYDAT_RELEASE`: `stations_<release>.rds`, `fit_<release>/`, `cal$obs`) | no | diversion: `cv$release == release`; small basin: station order and `obs` of `cv` against `cal`, and `sum(d$small) == 84` | values move, check stops (the stated values are 20260717's only) |
| the scoring code and the fit's decision files (`pooled_variant.txt`, `aet_decision.txt`, the stations file, all in `score_code_md5`) | no | `cv$code_md5 == score_code_md5` in both scripts | separate stop |
| the AET variant | no | file name fixed at `cv_aet-cfu.rds`; diversion also asserts `cv$aet == "cfu"` (small basin does not) | values move, check stops |
| the share code and band the run was made with (`zone_dist.txt`) | no | neither script calls `wb_zone_check()` | not read: both scripts read stored held-out values, not shares recomputed by the tree's code |
| the dry-zone set (`dry`), the 100 km2 cut | no (literals in the script) | the counts asserted beside (`sum(g$zone %in% dry) == 40`, `n24 == 9`, `sum(d$small) == 84`) | check stops |

Every input the token does not cover either has its own stop or, when it moves, moves the reproduced values and so stops the check. None fails toward pass: the token only selects which stated values a reproduction is held to, and a mismatch is a stop. Two of the four small-basin medians (both raw) and the diversion's all-gauge 27.5 % are the same on both runs, so they do not tell the runs apart; the adjusted medians and the dry and zone-24 MAEs do. The stated values were checked against `data/checks/wb_validation_20260717.txt`: line 63 (raw, under 100 km2, median +1.9) and line 106 (adjusted, +16.5) for Amendment 4; lines 74 (27.5), 91, 93, 99 and 100 for Amendment 2, whose gauge-weighted dry MAE is (19 x 24.1 + 4 x 44.3 + 8 x 32.6 + 9 x 93.7) / 40 = 43.48, printed 43.5. The tracked reports print the same values (wb_small_basin line 8; wb_gauge_diversion lines 40, 41, 68).

## Findings

- **[severity: fragile]** data/checks/wb_gauge_diversion_20260717.txt:4 (written by scripts/wb_gauge_diversion.R near line 533) — the report on run 042b51cc4a says the rule is "as changed by Amendment 1" and never names Amendment 2, though its stop condition now runs on baselines Amendment 2 stated, not ones the rule was run on. The sibling amendment in scripts/wb_small_basin.R (Amendment 4, same branch, same kind of change) makes its report name the amendment in the title and the reproduction line on any run but the registered one. The diversion report therefore reads as if its baseline check were the as-registered one; a reader of the tracked report alone cannot see that the 43.5 % and 93.7 % it reproduces were stated after the rule was registered.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: bug]** research/segment_group.md:45 — "On the blended build (#291) they differ by at most 1.0e-12" in any `q_m3s` or `runoff_mm` value. The cited reports print a larger maximum: data/checks/segment_group_BULK_20260717.txt lines 53 and 57, and segment_group_BULK_published_20260717.txt lines 46 and 50, give `max_abs_diff` 1.02e-12 for `q_m3s`. An "at most" bound written below the measured maximum is false at the precision the report prints (the sentence before it kept the old build's 1.2e-12 correctly as an upper bound). "at most 1.1e-12", or "about 1e-12", would hold.
  - **Rule:** code-check-r.md "Numeric routines that err at their edge, and `round()`"

- **[severity: bug]** research/water_balance_method.md:344 — the sentence whose range this diff edited ("Licensed use above the zone-24 gauges is 0–2 mm/yr; the overshoot is 26–289 mm. Even the full entitlement ... is two orders of magnitude short") keeps a quantifier the cited report does not support for every gauge: in data/checks/wb_gauge_diversion_20260717.txt line 186, Hedley Creek (08NL050) has L 2.1 mm against an overshoot of 235 − 186 = 49 mm, about 23 times, and the sentence's own ends (2 against 26 mm) are about 13 times; neither is two orders of magnitude. The quantifier predates this branch, but the sentence was revised here against the rerun report, so it is the moment to restate it ("one to two orders of magnitude", or per-gauge).
  - **Rule:** none

Checked and holding (no finding): the four stated medians and three stated MAEs and the line numbers both amendments cite; `data-raw/segment_vignette_data.R`'s gate check (the GATE line's two-decimal pair and the headline and raw blocks' nested rows, columns parsed as the existing `rep_mae()` does) against the validation report, and the bundle's `gate_mae` (30.6, 30.7, 17.8, 21.5) and `zone_band_km` (20); the article's limits guard and wording against those values; `research/monthly_error.md`'s changed figures against data/checks/gauge_monthly_compare_20260717.txt lines 29, 36, 49, 65, 66, 69, 74–77, 124–125 and the Fraser August row, and against wb_small_basin lines 8, 12, 59–72, 84–94; `research/water_balance_method.md`'s dry-zone, zone-24, licensed-use table, overshoot range, Greata and storage-flag figures against wb_gauge_diversion lines 40–41, 68, 72–74, 183–191 and the base commit's report; `research/wally.md` against wally_compare lines 130–140; `research/pcic_scenarios.md`'s "classes, shares and counts unchanged" (only the MAE wb column and provenance moved in pcic_coverage); the monthly bundle md5 the coverage report records equals the committed file's; the README example's change is explained in findings.md (stale since #102); the publish report's versions and live-build line match `research/discharge_publish.md`.

index, diff and changed files read from file
