# Code-check round 5 (#291)

## Checklist read

- code-check-python.md: in full; no Python in the diff, none applies.
- code-check.md: `## Mechanisms` intro, and the prose of all 14 Mechanisms H3s: in full for "A guard's scope, escape hatches, and remedies" (including "Compression runs both ways" and the termination-by-enumeration paragraph) and "One fact derived twice" (prose and rows); the opening paragraphs of the other 12 ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently"). `## Rules that stand alone` by index only.
- code-check-r.md: by heading; read in full "Numeric routines that err at their edge, and `round()`" (the diff's `round(x, 1) ==` guards against printed report values), "`strsplit()` drops a trailing empty field" (block_mae's `strsplit(..., " +")`), "`$` on a list partial-matches" (`ps$gate_mae`, `ps$zone_band_km`). 3 read, the rest by index line.
- code-check-shell.md, code-check-spatial.md: by index; no shell or spatial code in the diff. 0 headings read in full in each.
- index, diff and changed files read from file.

## Method

1. Each of 9f16e2b8's six edits read against its source: `data/checks/discharge_publish_20260717.txt` (live-build line 54, commit b3561e0a), `data/checks/channel_scale_pilot_20260717.txt` line 9, `scripts/scenario_basis.R` lines 173-196 plus the old (a8093a1a, the md5 the scenario report names) and current monthly bundles compared column by column in R, `data/checks/segment_group_BULK_20260717.txt` and `_SALR_` timing blocks, `data/checks/wb_zone_candidates_20260717.txt` lines 44-50, `data/checks/wb_share_snow_20260717.txt`, `wb_share_snow.txt` and `wb_validation_20260717.txt` line 21.
2. Every rerun report diffed against origin/main's copy (small basin, term, gauge diversion, WALLY, gauge monthly comparison, coverage, the three group reports, Gosnell's two), and every added prose line in research/*.md, CLAUDE.md, NEWS.md, README.md and the article (word diff) that states a figure, id, date, count or provenance claim checked against the report it rests on, including rows round 4's table did not cover.
3. Each moved report value grepped for in research/, CLAUDE.md, README.md, NEWS.md and vignettes/ by its old value (small basin: 27.7, 46.6/62.5, 57.4/50.9, +20.0/+6.0, 10.1, 54.4, 38.1, 19.1, −4.3, −6.0, 22.8, trait coefficients; term: −2 %, +47 %, +55 % held out; gauge diversion zone rows; WALLY 2.16, 87, 12.5; coverage MAE wb; SALR pick 17; sample column counts) and for other statements of the same fact ("shipped fit … 768876badf", "live build … a0318b7 / d554e3aa / 3e8a968", "not yet live", "upload owed").
4. The six channel-scale balance values read from the live part `segment_monthly/…/source=wet_balance/part-100.parquet` anonymously with duckdb (month 0, the six sites' segments from `scripts/channel_scale_sites.csv`): 0.1321, 33.8545, 105.0003, 9.3234, 2671.7651, 88.4284.

## The six round-4 fixes

| # | fix | source | verdict |
|---|---|---|---|
| 1 | discharge_publish.md:179 "whose live-build line names the blended build, live since 2026-12-15" | report line 54 names a1f0a66c / 7282f2f3; b3561e0a dated 2026-12-15 | true; the bullet keeps its label "The live build (2026-11-27 …)", dated, so not wrong |
| 2 | pcic_channel_scale.md:3 "the published build then live (… d554e3aa…)" | pilot report line 9 d554e3aa; report dated 2026-11-22 | true |
| 3 | segment_group.md:32 "(9.2, 2.3, 1.0 and 7.4 s in #291's rebuild …)" | BULK report: sampling 9.2, accumulation 2.3, fit 1.0, published read 7.4; SALR sentence 2.4/0.3/0.2/2.9 still holds | true |
| 4 | water_balance_method.md:134 kept "on the fit before blending … and on 2025-10-14 (0.866 → 0.880)"; share rows hold on both fits; flow rows and bullets' monthly errors are the fit before blending's | wb_share_snow_20260717 (0.8558 → 0.8735), wb_share_snow.txt (0.8659 → 0.8803); bullets' +8 to +16 → 0 to +11 match the report's month row | true; "zone 27 gets worse on both fits" holds under either reading of "both fits" (2025-10-14: 0.635 → 0.448) |
| 5 | wally.md:55 "on the fit before blending, which #199 scored" | candidates report lines 47-50, run 768876badf | true |
| 6 | pcic_scenarios.md:3 "reads observed flow, area and routed PCIC's flow, none of which moved" | scenario_basis.R:176-196 reads `area_km2`, `obs_mm`, `routed_mm` (filter), `linear_feature_id`; old and current bundles identical in all of these over 4,095 rows; report names the old bundle a8093a1a | true (also task_plan.md:23) |

No fix introduced a new wrong claim.

## Further claims checked (beyond round 4's 64)

| item | file | source | verdict |
|---|---|---|---|
| 84 small / 231 larger gauges | monthly_error.md:32 | sb:4 | holds |
| tercile contrasts ≥ +10 in every class; zones 08, 28 below | monthly_error.md:32 | sb:47-60 | holds |
| 48 PCIC basins, raw +14.8 %, compensating | monthly_error.md:34 | sb:86-95 (raw unchanged; adjusted moved 27.7 → 22.5, not quoted anywhere) | holds |
| under 100 km² +14 to +33 % by season | monthly_error.md:31 | gmc:74 (+14.5 … +32.8) | holds |
| ±10 % from 100 km² up, except autumn −16, Jul–Aug −21 above 10,000 | monthly_error.md:31 | gmc:75-77 | holds |
| Fraser August balance R² 0.91, log 0.96, median abs error 0.37 | monthly_error.md:89-91 | gmc:190, 212 | holds |
| term: registered verdicts unchanged; only "reported, not deciding" held-out errors moved | water_balance_method.md:287 | term report diff (lines 3, 46, 47, 49) | holds; old held-out values quoted nowhere |
| zone-24 overshoot 26–289 mm, licensed use 0–2 mm, an order of magnitude at every gauge, Greata 243 vs 50 (+386 %), Hedley 49 mm vs 8.5 | water_balance_method.md:294, 342-344 | gd:183-191 per gauge (cv − obs: 96, 98, 289, 49, 147, 54, 193, 26, 46) | holds |
| every LOO and sensitivity "not gauge side" | water_balance_method.md:337 | gd:74-121 | holds |
| WALLY: per-zone balance columns moved, median 60 and "1 of 25" unchanged; no zone value quoted in prose | wally.md | wally diff | holds |
| BULK parity 1.02e-12, SALR 9.24e-14 (≤ 1.02e-12); upstream 1.44e-12 / 4.06e-15; 12 within 1e-9, 1 exact | segment_group.md:36-45 | BULK/SALR reports | holds |
| SALR picked balance 17 → 6, BULK 813 → 793, sample columns 69 → 71 / 63 → 65 | — | group reports | quoted nowhere |
| BULK from the published fit 0 differing on a1f0a66c | segment_group.md:57 | BULK_published:43-57 | holds |
| six-site balance on the blended build 0.13, 33.85, 105.00, 9.32, 2,671.77, 88.43 | pcic_channel_scale.md:42 | live part-100 read (step 4) | holds (round 4 had it "per record") |
| coverage: classes, shares, counts unchanged | pcic_scenarios.md:3 | 0 of 246 group rows differ outside the last column; summary block unchanged | holds |
| coverage: "each group's balance error moving" | pcic_scenarios.md:3 | MAE wb unchanged at 17 of 147 gauged groups | **wrong (F1)** |
| coverage report names runoff_products_compare for both | pcic_scenarios.md:34 | coverage:34-35 | holds |
| README routed row 118 32 24 20 55 221 299 250 182 118 95 71 46 | README.md:37 | monthly bundle, segment 17057325 | holds |
| Gosnell: only digest and parts read moved | chinook_sites.md:3, 115 | report diffs (window table unchanged) | holds |
| Amendment 2 values and report lines; Amendment 4 values and report lines; switch keys | scripts | wb_validation:63, 74, 91, 93, 99, 100, 106; sb:7-8; gd:3-4 | holds |
| CLAUDE.md's four changed passages | CLAUDE.md:36, 44, 45, 77 | the scripts and data-raw | holds |
| article band clause and gate bullet (30.6 vs 30.7, 17.8 vs 21.5) | segment-discharge.Rmd | bundle `gate_mae`, `zone_band_km` 20 | holds |
| "not yet live", "upload owed" and similar | all prose | grep | none left on the discharge build |
| other copies of "the shipped fit is run X" | research/ | grep | **one stale copy (F2)** |

Set checked: the 6 fixes and 27 further items above (several rows hold more than one figure; about 60 figures), plus the old-value and same-fact greps of step 3 across research/, CLAUDE.md, README.md, NEWS.md and vignettes/.

## Findings

- **[severity: fragile]** research/pcic_scenarios.md:3 — The header the branch wrote says the coverage report was "rerun by #291: classes, shares and counts unchanged from build a0318b7, each group's balance error moving". In the tracked report the last column (MAE wb) changed at 130 groups. Of the 147 groups with a scored gauge, 17 kept the same value (BULL, CARR, DEAL, DEAR, GRAI, KITR, KLAR, LBTN, LPCE, LSKE, MFRT, MORI, MPRO, MURR, PINE, TUYR, UPCE), as expected far from a zone line. "each" is wrong. Write "the balance error moving at 130 of the 147 groups with a scored gauge", or "groups' balance errors moving". The rest of the parenthesis holds: no other column of the 246 rows moved.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression: a sentence that gained a quantifier is unsupported until the source is checked)

- **[severity: fragile]** research/runoff_products.md:3 — The header still reads "The shipped fit (HYDAT 2026-07-17, province run 768876badf)". The branch changed this same fact in wally.md:3 and monthly_error.md:3 (shipped fit now 042b51cc4a). research/water_balance_method.md:11 now says the runoff-products report (#297) was not rerun and describes the fit before blending. This file is the one copy that still calls 768876badf "the shipped fit". It predates the branch: main already shipped 042b51cc4a in its fit, and the branch did not touch the file. It is still a second copy of a fact the branch moved. Relabel it "the fit before blending (province run 768876badf; not rerun on the blended fit, #297)". The report it names is a record of that run (accepted convention), so only the label is wrong.
  - **Rule:** code-check.md "One fact derived twice" (a figure held in N copies is N facts; each review round fixes the copy it was shown)

Notes, not findings:
- discharge_publish.md:179 keeps the bullet label "**The live build** (2026-11-27, unsigned)". Its date and the corrected parenthesis make it read as the build live then. The 2026-12-15 anonymous read that the header cites has no Evidence bullet of its own. That is a gap, not a wrong claim.
- water_balance_method.md:134 names "the monthly-flow and peak-month rows" as the fit before blending's. The table's Liard January error row and zero-flow gauge-months row are also flow rows. They are covered only by reading "monthly-flow rows" broadly, and the table's column header ("fit before blending") already labels every row.
- data-raw/segment_vignette_data.R compares `round(gate_mae, 1) ==` against the report's printed one-decimal values. At a half that fails toward refusal, never toward pass, and today's values (17.80, 21.52) are not halves.

Two findings, both prose. Neither moves a report, bundle or verdict.
