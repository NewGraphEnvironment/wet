# Code check, round 2 (#291)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of the 14 H3s under `## Mechanisms`, table rows skipped; "Documentation Staleness" read from the index's standalone rules. Other standalone and Security headings: index only.
- code-check-r.md: read 3 headings ("Numeric routines that err at their edge, and `round()`"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "A `data-raw/` script must load the source tree, not the installed package"); 133 not read.
- code-check-shell.md: 0 headings read, 77 not read (no shell in the diff).
- code-check-spatial.md: 0 headings read, 101 not read (no spatial code in the diff).

## Round 1's three fixes (75f083f5)

- Fix 1 (licensed-use report names Amendment 2 off the registered run): `scripts/wb_gauge_diversion.R` lines 535-537 append the clause on any run but `768876badf`; the tracked report's line 4 carries it on `042b51cc4a`. Behaviour holds. The token's coverage is unchanged by the fix (it touches only the printed rule line), so round 1's table stands. See finding 2 for what "the run the rule was run on" names.
- Fix 2: `research/segment_group.md:45` "at most 1.02e-12" equals the printed maximum (`segment_group_BULK_20260717.txt` lines 53, 57; `_published` 46, 50; SALR's 9.24e-14 and 4.55e-13 lower). Holds.
- Fix 3: zone-24 L against cv − obs from the report's gauge rows (lines 183-191): 08LG016 0.3/96, 08NL036 1.7/289, 08NL050 2.1/49 (23x, the smallest), 08NM134 0.1/147, 08NM173 0.1/193, the other four L 0. "At least an order of magnitude short at every zone-24 gauge" holds; "0–2 mm/yr" (max 2.1) and "26–289 mm" hold.

## Findings

- **[severity: fragile]** research/water_balance_method.md:215 — "The semi-arid interior plateaus (zones 15, 17, 23, 24; 40 gauges) score 43.5 % (from the fit's stored held-out scores, `cv_aet-cfu.rds`; no report prints it)". This branch reran the licensed-use check on the refit, and its tracked report now prints exactly that figure: `data/checks/wb_gauge_diversion_20260717.txt` line 41, `dry 40 ... 43.5%` (held-out MAE, all 40 gauges). Before the rerun that report printed the old fit's 42.8 %, so the parenthetical was true on main and this branch made it false. The sentence is not in claims.md and the branch did not touch it; the next reader is sent to the rds for a value a tracked report holds.
  - **Rule:** none

- **[severity: fragile]** research/water_balance_method.md:337, scripts/wb_gauge_diversion.R:394 and 398, CLAUDE.md:44 — the licensed-use check never ran on province run `768876badf`. On main its report's only version (commit 6d752b50, line 3) names province run `962a9cc2c4` with scoring code 94d05b19…, and the branch deleted the one sentence that said so (main's water_balance_method.md line 11, "The gauge-diversion report names the run set aside before #16 (`962a9cc2c4`), as it ran"). The branch's text now attributes that run's results to `768876badf`: water_balance_method.md:337 "not gauge side on both fits (on the fit before blending zone 24's MAE was 92.8 %, the dry zones' 42.8 %, and returning every licensed m³ lowered them 0.5 and 1.2 points)", where this file defines "the fit before blending" as run `768876badf` (line 11); Amendment 2's "As run on the fit before blending the verdict was 'not gauge side'" (line 398); CLAUDE.md's "`768876badf`'s as run"; and round 1's fix, whose commit message calls `768876badf` "the one its rule was run on". Behaviour is unaffected: `768876badf`'s validation zone rows (commit c166af07: 23.3, 47.5, 30.7, 92.8, all 27.5) give a gauge-weighted dry MAE of 42.84, so the switch entry equals the registered stop and a run there reproduces it. But the 0.5 and 1.2 point falls, and the verdict "on both fits", were measured on `962a9cc2c4`'s held-out predictions, which agree with `768876badf`'s only as far as the matching MAEs show. Either restore the disclosure (the registered run was `962a9cc2c4`; `768876badf` states the same baselines), or reword the three places to say the check ran on `962a9cc2c4`.
  - **Rule:** none

## Checked and holding

- `data-raw/segment_vignette_data.R`: `fit_dir`, `score_code_md5`, `key_dir` and `wb_zone_check()` come from `scripts/wb_cv_lib.R` (which sources `scripts/wb_fit_lib.R`); `cv_v`/`raw_v` are saved in `cv_aet-<AET>.rds` (wb_validate.R line 229); the GATE line matches "(MAE 30.57 % vs 30.69 %)"; `block_mae()` reads column 7 (MAE%) of the first `nesting nested` row after the headline block (line 76, 17.8) and the raw block (line 33, 21.5). Bundle `gate_mae` 30.57336, 30.68779, 17.79982, 21.52185 and `zone_band_km` 20; `wb_zone_check()` holds the band to the run's stamp before `wet_zone_band_km` is read.
- The article's limits guard (headwater gain under a point, nested gain larger) holds on those values; `pct1()` prints 30.6% against 30.7% and 17.8% against 21.5%.
- NEWS: recomputed from `segment_values.rds` — 283 scored gauges, routed closer at 176, balance yearly MAE 27.28 % there (27.45 % at 315); every registered verdict unchanged (term check: verdicts and lever unchanged, only held-out error lines moved; small basin: concentrated, undecided, compensating; licensed use: not gauge side).
- research/monthly_error.md against gauge_monthly_compare lines 29, 36, 49, 65, 66, 69, 74–77, 124–125, 146–158, 215 (April +8.1; seasons max 6.2; zone 08 10.1–29.0; 25 41.4/30.4; 28 32.4/35.5; zone 24 47.2–62.3; under 100 km² 14.5–32.8; above 10,000 km² SON −16.3, Jul–Aug −21.3, JJA −10.8; NSE 0.63/0.83; gap 0.19; Fraser August APE 0.37; checks 2 and 3 unchanged), and against wb_small_basin lines 8, 12, 55–59, 68–69 and main's report lines 8, 12, 68–69 for the "before blending" figures.
- research/wally.md against wally_compare lines 130–140; research/pcic_scenarios.md: the coverage report's group table differs from main's only in the last column (MAE wb), header and two corrected lines; research/discharge_publish.md against discharge_publish lines 8, 9, 54–60, 852; research/chinook_sites.md: Gosnell's site reports change only the digest and part md5 lines; research/pcic_channel_scale.md's six values match findings.md line 108.
- water_balance_method.md's licensed-use table (0.6, 1.4 at f = 1), Greata (243/50 = +386 %, S 0.14), storage flags (1 dry, 2 in zone 28), raw-by-zone mean errors (+62.7, +47.5, +21.5, +93.1) against the refit's validation report.
- README example: the balance's months weight to 118.8 m³/s, printed 119.

index, diff and changed files read from file
