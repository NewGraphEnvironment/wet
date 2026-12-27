# Code-check round 4 (#291)

## Checklist read

- code-check-python.md: in full (9 headings); no Python in the diff, none applies.
- code-check.md: `## Mechanisms`, prose of "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" (including the termination-by-enumeration and compression paragraphs), "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires"; the remaining 7 Mechanisms H3s by index line only (not read: 7).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: by index; the diff's code is base R report parsing (`grep`, `strsplit`, `as.numeric`, `round() ==`, `switch()` on a run token) and a comment block, which no indexed heading's tool or shape beyond the index line covers. Headings read in full: 0 of each.
- index, diff and changed files read from file.

## Method

1. Listed every added or changed line in research/*.md, CLAUDE.md, NEWS.md, README.md and the article's prose (`git diff --word-diff origin/main...HEAD`) that states a figure, id, date, count or provenance/reproduction claim.
2. For each changed figure, grepped research/, CLAUDE.md, README.md, NEWS.md, vignettes/ for the old value and for other sentences stating the same fact (old values: 14.3, +14 %, −6.7, +21.0, 33.7, +2.7, 15.6, +3.8, 34.9, 42.8, 92.8, 26–245, 87 %, 12.5, 2.2, 0.64, 0.20, 170 of, 27.2, +10 %, 3,449, 4,825, 336, 1.2e-12, a0318b7, d554e3aa, "not yet live", "margin arm", 3,213,337, 1,319,506, 33.36, 1.44 GB, 31.48).
3. Checked each item against the tracked report it rests on, the live manifest (fetched anonymously, 2026-12-15: built 2026-12-05T01:46:19Z, a1f0a66c, 512 parts, 33.354 GB, SETN 372.7 MB), the bundles (read with Rscript), `data/logs/291/` and the planning records.

## Enumeration (64 items)

| # | item | file:line | source | verdict |
|---|---|---|---|---|
| 1 | NEWS: blended build live since 2026-12-15 | NEWS.md:3 | commit b3561e0a; manifest | holds |
| 2 | NEWS: 20 km band | NEWS.md:3 | segment bundle `zone_band_km` = 20 | holds |
| 3 | NEWS: routed closer at 176 of 283 | NEWS.md:3 | recomputed from segment_values.rds: 176 of 283 | holds |
| 4 | NEWS: balance yearly error 27.3 % on those gauges | NEWS.md:3 | recomputed: 27.28 % (283), 27.45 % (315) | holds |
| 5 | NEWS: every registered verdict holds | NEWS.md:3 | sb, gd, term, wally, gmc reports | holds |
| 6 | README: balance row 119 34 28 28 85 281 334 205 119 86 93 81 46 | README.md:38 | monthly_values.rds segment 17057325 | holds |
| 7 | CLAUDE: Amendment 2 description | CLAUDE.md:44 | scripts/wb_gauge_diversion.R | holds |
| 8 | CLAUDE: Amendment 4 description | CLAUDE.md:45 | scripts/wb_small_basin.R | holds |
| 9 | CLAUDE: wb_share_snow.R is #16's record, guard refuses refit | CLAUDE.md:36 | script header | holds |
| 10 | CLAUDE: article limits from bundle provenance | CLAUDE.md:77 | data-raw/segment_vignette_data.R | holds |
| 11 | Amendment 2: validation lines 74/91/93/99/100, dry 43.5 weighted | scripts/wb_gauge_diversion.R | wb_validation:74,91,93,99,100 → 43.48 | holds |
| 12 | Amendment 4: lines 63 and 106 | scripts/wb_small_basin.R | wb_validation:63 (+1.9), 106 (+16.5) | holds |
| 13 | research README: segment_group row | research/README.md:19 | segment_group reports | holds |
| 14 | research README: discharge_publish row | research/README.md:22 | b3561e0a | holds |
| 15 | research README: monthly_error row (+16.5, raw +1.9, from +14, zone 24 +47 to +62) | research/README.md:26 | sb:8, gmc:65 | holds |
| 16 | chinook: digest 7282f2f3, same values on d554e3aa | research/chinook_sites.md:115 | gosnell reports diff | holds |
| 17 | chinook header: four reports, only digest and parts read moved | research/chinook_sites.md:3 | report diffs; snow reports unchanged | holds |
| 18 | channel scale: six balance values on blended build | research/pcic_channel_scale.md:42 | findings.md (read 2026-12-15; no log) | holds per record |
| 19 | channel scale header: "the live published build (… d554e3aa…)" | research/pcic_channel_scale.md:3 | manifest (live is 7282f2f3) | **stale (F2)** |
| 20 | pcic_scenarios: coverage on a1f0a66c; classes/shares/counts unchanged | research/pcic_scenarios.md:3 | old vs new report: only provenance, two lines, last column differ | holds |
| 21 | pcic_scenarios: scenario-basis report reads only observed flow and area | research/pcic_scenarios.md:3 | scripts/scenario_basis.R:176-177 also reads routed_mm | **imprecise (F6)** |
| 22 | pcic_scenarios: coverage report names runoff_products_compare | research/pcic_scenarios.md:38 | pcic_coverage report | holds |
| 23 | segment_group: Verified, run 042b51cc4a, build a1f0a66c | research/segment_group.md:3 | BULK/SALR reports lines 3, 27 | holds |
| 24 | segment_group: ≤1.02e-12; 1.4e-12 BULK; 4.1e-15 SALR; identical() samples | research/segment_group.md:45 | BULK:19,23,53; SALR:19,23 | holds |
| 25 | segment_group: break 3,341 / 4,693 / 340 | research/segment_group.md:47 | logs/291 drop-MORR report:50,54 | holds |
| 26 | segment_group: BULK from published fit 0 differing | research/segment_group.md:57 | BULK_published:44-60 | holds |
| 27 | segment_group: 1.4e-12 / 4.1e-15 (second copy) | research/segment_group.md:36 | same | holds |
| 28 | segment_group: BULK 8 s sample, 2 s accumulate, under 1 s fit, 3 s read | research/segment_group.md:32 | BULK:39-48 now 9.2, 2.3, 1.0, 7.4 | **stale (F3)** |
| 29 | wally: R² 88 %, RMSE 11.9 | research/wally.md:11,53 | wally:139 | holds |
| 30 | wally: ratio 2.1 (2.09); routed 1.8 | research/wally.md:51 | wally:132 | holds |
| 31 | wally: median zone 90/83, balance 60, routed 74, 1 of 25 | research/wally.md:11,47-50 | wally:130-133 | holds |
| 32 | wally: two runs byte-identical on both fits | research/wally.md:3 | logs/291 wally_compare_1/2, report_1 = tracked; #188 on 768876badf | holds |
| 33 | wally: slope+solar +4.1 %, −11.6 to +15.5 % unqualified | research/wally.md:55 | wb_zone_candidates report (run 768876badf) | **unqualified (F5)** |
| 34 | discharge_publish: build of 2026-12-05, a1f0a66c, 87aa0663, fd6df743, 042b51cc4a, crate 0.24.0 | research/discharge_publish.md:7 | manifest | holds |
| 35 | discharge_publish: 382 of 512, 201 of 248 | research/discharge_publish.md:7 | commit b3561e0a message | holds per record |
| 36 | discharge_publish: 33.35 GB; 1.16 / 0.73 / 31.47; SETN 373 MB | research/discharge_publish.md:9-17 | manifest sums 33.354 / 1.157 / 0.728 / 31.469; SETN 372.7 MB | holds |
| 37 | discharge_publish: fit/ 247 files, 1.46 GB; digest 7282f2f3… | research/discharge_publish.md:17 | publish report:8-9; manifest | holds |
| 38 | discharge_publish: wet_balance on 042b51cc4a, descriptions say blended | research/discharge_publish.md:22 | manifest sources and fit entries | holds |
| 39 | discharge_publish: 130 identical, 105 + 25; 10,656 / 8,622 | research/discharge_publish.md:24 | old report line 54 (130 of 512); wb_refit_changes | holds |
| 40 | discharge_publish: BUILD 3 h 43 min, 15,040,448,264 values | research/discharge_publish.md:26 | moved from main's text | holds |
| 41 | discharge_publish: check counts "the build before it read the same" | research/discharge_publish.md:102 | 08a8c552 vs current report: counts identical | holds |
| 42 | discharge_publish: 3,219,925 / 1,312,918; before 3,213,337 / 1,319,506 | research/discharge_publish.md:148 | publish report "what a reader sees" | holds |
| 43 | discharge_publish: older than the live build of 2026-12-05, a1f0a66c | research/discharge_publish.md:156 | manifest | holds |
| 44 | discharge_publish: live since 2026-12-15, moved pick at 10,656 | research/discharge_publish.md:166 | wb_refit_changes | holds |
| 45 | discharge_publish Evidence: "The live build … whose live-build line still names that digest" | research/discharge_publish.md:179 | report line 54 names a1f0a66c / 7282f2f3 since b3561e0a | **false (F1)** |
| 46 | monthly_error: April +8 %, no season over 7 % | research/monthly_error.md:9 | gmc:29 (+8.1), gmc:36 (max +6.2) | holds |
| 47 | monthly_error: +16.5 (+14.3 before), +3.0, +9.8 past +5 | research/monthly_error.md:11 | sb:8, sb:68 | holds |
| 48 | monthly_error: zone 08 +10 to +29; 25 +41/+30; 28 +32/+36; 24 +47 to +62 | research/monthly_error.md:24-27 | gmc:49,66,69,65 | holds |
| 49 | monthly_error: +14 to +33; autumn −16, Jul–Aug −21 above 10,000 km² | research/monthly_error.md:32 | gmc:74,77 | holds |
| 50 | monthly_error: +1.9/+16.5, −15.1/−6.4, +17.0, +22.9 (+21.0) | research/monthly_error.md:33 | sb:8,12 | holds |
| 51 | monthly_error: +3.0, 40.4→33.1, 0.4 points, −4.2 to +9.8, area +5.5 / 34.6; old-fit figures labelled | research/monthly_error.md:35 | sb:68-69; main's text | holds |
| 52 | monthly_error: size table 0.63 / 0.83; 0.87, 0.93, share NSE unchanged | research/monthly_error.md:40-44 | gmc:124-127 | holds |
| 53 | monthly_error: 0.11 and 0.19 | research/monthly_error.md:46 | gmc:124 (0.63−0.44; 0.91−0.80) | holds |
| 54 | monthly_error: Fraser August 0.37; R² 0.91, 0.96 unchanged | research/monthly_error.md:89-91 | gmc:190,212 | holds |
| 55 | monthly_error: checks 1–3 balance-side figures unchanged in prose | research/monthly_error.md:56-67 | gmc diff: check 2/3 lines unmoved | holds |
| 56 | monthly_error header: two runs each time (sb); #291 gmc rerun once | research/monthly_error.md:3 | logs/291 sb reports 1,2 = tracked; one gmc log | holds |
| 57 | wbm line 11: report lists (rerun / not rerun, which fits) | research/water_balance_method.md:11 | report headers (gate main stems, snow share, runoff products, candidates) | holds |
| 58 | wbm snow shares: kept 0.8558 → 0.8735; share rows hold on both fits | research/water_balance_method.md:134 | wb_validation:21; findings (cv_shares identical) | **sentence broken (F4)** |
| 59 | wbm: 43.5 % printed by licensed-use report | research/water_balance_method.md:215 | gd:41 | holds |
| 60 | wbm dry interior: 43.5 / 93.7 (42.8 / 92.8 before) | research/water_balance_method.md:289 | gd:40-41 | holds |
| 61 | wbm: 0–2 mm against 26–289 mm (both copies); order of magnitude at every zone-24 gauge | research/water_balance_method.md:294,342 | gd:183-191 (cv−obs 26..289; L ≤ 2.1, Hedley 49/2.1) | holds |
| 62 | wbm: #45's numbers set on 962a9cc2c4; 768876badf same values (bf59b136) | research/water_balance_method.md:296 | c166af07's validation: all 27.5, headwater 30.7, nested 17.6; gd rerun 42.8 | holds |
| 63 | wbm: licensed-use verdict on both fits; table 93.7/43.5/0.6/1.4 | research/water_balance_method.md:337-341 | gd:40-41,73; logs/291 old_wb_gauge_diversion | holds |
| 64 | wbm: small basins +16.5, every verdict as before; #334, #335 | research/water_balance_method.md:347,379 | sb:59,72,94; gh issue titles | holds |

Also re-derived: the article's limits bullet (30.6 % against 30.7 %, 17.8 % against 21.5 %; bundle `gate_mae` 30.57/30.69/17.80/21.52, held to wb_validation:17, 33, 76) and band clause (20); bf59b136's three edits (items 61, 62, 56): all hold.

## Findings

- **[severity: fragile]** research/discharge_publish.md:179 — The Evidence bullet reads "**The live build** (2026-11-27, unsigned): the manifest's parts digest equals the report's as it then stood (#208's BUILD; the tracked report is now the blended BUILD, whose live-build line still names that digest)". Since b3561e0a the tracked report's live-build line (`data/checks/discharge_publish_20260717.txt:54`) names a1f0a66c and 7282f2f3…, not d554e3aa, and a0318b7 is no longer the live build. The branch rewrote "What is published now" for the upload but left this second copy of the live-build provenance, a present-tense claim now false. Reword as "the build then live" and drop or correct the "still names that digest" clause (the receipt's 153,211 bytes happen to equal the new receipt's size too, so a reader cannot tell which build is meant).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (terminate by enumerating every claim; a present-tense justification must track its referent)

- **[severity: fragile]** research/pcic_channel_scale.md:3 — The header the branch dated 2026-12-15 still says the report read "the live published build (512 parts, parts digest d554e3aa…)". That build is no longer live (manifest: 7282f2f3…). Line 42, edited on this branch, correctly calls it "the build the pilot read". Write "the build then live" here as well.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a present-tense justification must track its referent)

- **[severity: fragile]** research/segment_group.md:32 — "How long it takes" restates the BULK report's timings: "BULK takes 8 s to sample, 2 s to accumulate and under a second to apply the fit, with 3 s to read its published rows". The rerun report this branch tracks (`data/checks/segment_group_BULK_20260717.txt:39-48`) gives sampling 9.2 s, accumulation 2.3 s, fit 1.0 s and published read 7.4 s. The header's 2026-12-15 entry dates this rerun, so the stale timings read as current. SALR's sentence still holds (2.4, 0.3, 0.2, 2.9). Update it from the report, or date the sentence to its run.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a second copy of a fact the rerun moved)

- **[severity: fragile]** research/water_balance_method.md:134 — Splitting the sentence broke the second verdict. Main read "**Result: kept** on the fit before blending (…) and on 2025-10-14 (median share NSE 0.866 → 0.880; …):". It now reads "…the monthly-flow and peak-month rows, which scale the shares by the annual balance, are the fit before blending's and on 2025-10-14 (median share NSE 0.866 → 0.880; …):". That ties the 2025-10-14 result to the monthly-flow rows, which is wrong, and leaves "kept on 2025-10-14" with no verb. The edit also dropped main's scope over "the bullets under it". The "Where it helps" bullet's monthly-error figures (+8 to +16 % → 0 to +11 %) and the Liard January row also scale by the annual balance, so they are the fit before blending's, and now nothing says so. Restore "kept … and on 2025-10-14" as its own clause, and name the bullets' flow figures with the rows.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression runs both ways: a rewording that drops a condition)

- **[severity: fragile]** research/wally.md:55 — The candidate result "it stays undecided at the small gauges (median +4.1 %, interval −11.6 to +15.5 %)" belongs to the fit before blending (`wb_zone_candidates_20260717.txt`, run 768876badf). In this file it has no qualifier, while the header now names the shipped fit as 042b51cc4a. The branch qualified the other two copies of this fact: research/monthly_error.md:35 ("On that fit … The slope-and-solar figures are the fit before blending's") and research/water_balance_method.md:347 ("on the fit it was scored on"). Add "on the fit before blending" here.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (every copy of a changed fact)

- **[severity: fragile]** research/pcic_scenarios.md:3 — "the scenario-basis report names the gauge bundle made before blending, from which it reads only observed flow and area, which did not move". `scripts/scenario_basis.R:176-177` also reads `routed_mm` and filters on `routed_mm / obs_mm >= routed_far_low`. Routed did not move either (gmc routed columns unchanged), so the conclusion holds, but "only observed flow and area" is not what the code reads. Say "observed flow, area and routed PCIC, none of which moved". The same wording is in planning/active/task_plan.md:23.
  - **Rule:** code-check.md "A proxy is not the property" (a sentence describing what a script reads is a claim about the code; read the code)

Six findings, all prose. None moves a report, bundle or verdict.
