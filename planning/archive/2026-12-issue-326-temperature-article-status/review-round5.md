# Code check, round 5 (#326)

## Checklist read
- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of the H3s under `## Mechanisms`, read closely for "A guard that fails toward pass" (its "A comment stating a property is an unexecuted claim" paragraph), "A proxy is not the property", "A guard's scope, escape hatches, and remedies" (its terminate-by-enumeration paragraph) and "One fact derived twice" (a line number is a derived fact: every line below is re-derived at HEAD 2055dc2a). The other ten Mechanisms H3s skimmed by heading and opening paragraph; tables skipped. `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs` not read: no heading names a tool or pattern the diff uses (about 30 headings).
- code-check-r.md: no heading re-read this round; the code changed since round 4 is none (2449ed7f..2055dc2a touches only `research/temperature_network_model.md` and the round 4 review file). About 150 headings not read.
- code-check-shell.md, code-check-spatial.md: not read; no shell or spatial code in the diff.

What was checked, beyond reading (HEAD 2055dc2a, in a detached worktree in the session scratchpad; scratch scripts there):
- `git diff --stat 2449ed7f HEAD`: only line 53 of `research/temperature_network_model.md` and `planning/active/review-round4.md` changed since round 4, so every other row's line still points where round 4 read it.
- Placement, re-measured: both `inst/extdata/temp_loggers/*_placement.csv` (the glob matches exactly `nhg_15053907` and `ubr_20261204`), 50 rows, 45 `placed` (Nechako 28 of 32, upper Bulkley 17 of 18), all 45 `tree_leg` "on tree"; the 5 unplaced have reason "no candidate on the named stream and none within 100 m". `linear_feature_id` joined to `whse_basemapping.fwa_stream_networks_sp.stream_order` on the local fwapg, no NA: Nechako 1:2, 3:1, 4:3, 5:4, 6:11, 7:3, 8:4; upper Bulkley 3:2, 4:2, 5:8, 6:4, 8:1. Order 1 or 2: 2; order 5 to 8: 35; 3 or 4: 8 (2 + 8 + 35 = 45). Identical on `tree_linear_feature_id`. Two sites share one segment; the count is of sites, as the sentence says.
- "their": the sentence's antecedent is "the logger records (#215, #269)", the only two series in wet (the two registries' placement files); #215 also names Weigert Creek, which is not in wet and has no placement file, so "their 45 placed sites" is the placement files' 45. Holds.
- "as they stand" / no holdout on loggers: `research/station_temperature_fill.md:169` ("no logger series was held out") and `:171` ("no small-stream loggers in the holdout (#215)"); #253 (score the baseline on the logger pool) OPEN, #269 CLOSED with #253 left as its own issue; `data/checks/` holds no logger-pool baseline report. The sentence claims only the placement, not a holdout, so it holds either way.
- Bundle: `temperature_values.rds` at HEAD against 7c041ab3: every element `identical()` but the new `baseline` and `provenance$commit`; `baseline$gsdd_mae` = 97.5, 412.8, 293.9, 308.2, 414.1, 298.0, 319.7, stations 209, left_out 0, pick "regression", each equal to `data/checks/temp_baseline.txt`.
- Chain CSVs: `model` fed by air_reach, baseline, discharge, network, all `in_place`; `building` absent from the nodes, edges, registry, article, data scripts and test (grep).
- Body prose recounted with the `wordcount` chunk's steps: 1,338, under 1,350.
- The two report extracts for the Nechako (fish-passage-22b lines 38–62, 118–138) and Skeena (skeena-stream-temp-25 lines 50–62) sentences.
- Issues: #213, #269 closed; #214, #215, #219, #223, #253 open.
- Copies elsewhere: grep outside `planning/archive/` for "What is not known yet", `season_mae`, "not in `wet` yet", "being built (orange)", "word cap is 1,200": none. `README.md:46` ("not all built yet") still holds. `research/temperature_network_model.md`'s other discharge and logger lines (3, 19, 24, 43, 63, 64) do not contradict line 53.

## Clean
No issues found.

The rewritten sentence at `research/temperature_network_model.md:53` holds word by word: "2 of their 45 placed sites are on streams of order 1 or 2, 35 on order 5 to 8", the glob and the join it names, and "as they stand" (no logger series is held out yet; #253 is open).

## Notes (not findings)
- `research/temperature_network_model.md:19` still calls them "the small-stream loggers", 34 lines above the file's own measurement that 2 of 45 placed sites are on order 1 or 2. This is the accepted series-name class, already being raised with the owner; listed so that question covers this copy as well.
- The test comment at `tests/testthat/test-vignette_data.R:371` and `planning/active/progress.md` were not in round 4's table; they are added below (T1, P4), with the task plan's bundle and registry bullets (P5).

## Enumeration

Round 4's 53 rows re-walked at HEAD 2055dc2a. Rows not listed individually below hold exactly as round 4 recorded them, at the same lines (nothing outside line 53 of the research file moved since 2449ed7f), and each was re-read against its source above: A1–A24, A26, C1–C8, D1–D2, R1, R2, R4–R6, P1–P3, X1–X2, N2–N6 (50 rows, all holding). A25 and R3 stay "replaced" (by round 3's fixes).

| # | where | claim | verdict now |
|---|---|---|---|
| N1 | research/temperature_network_model.md:53 | "Nor would the logger records (#215, #269) settle it as they stand: 2 of their 45 placed sites are on streams of order 1 or 2, 35 on order 5 to 8", from the placement files joined to stream order, read 2026-12-15 | holds (rewritten in 2055dc2a): 2 and 35 of 45 placed, both series' files, no NA in the join; no logger held out (#253 open), which "as they stand" leaves true |
| A17/A18 | Rmd:499-500, 506-508 | chunk comments: mean over stations of a station's MAE, rounded to 5; pick, better of two, leak-free within 5, every station scored | holds: report line 9 and the scores table; 298.0 vs 295, 414.1 vs 415 |
| C3 | CLAUDE.md:81 | every input to the network model in place, discharge among them | holds: `feeds("model")` all `in_place` |
| A26 | Rmd:676 | cap 1,350; comment "1,200 when first written" | holds: 1,338 words; 7c041ab3 had 1,200 |
| T1 | tests/testthat/test-vignette_data.R:371 | comment: the baseline's scores, every run in both pools, the benchmark lowest | holds: 7 names (benchmark plus mean, regression, donor in each pool); `which.min` is benchmark (97.5) |
| P4 | planning/active/progress.md | commits a7485a2d (article, chain, data script), f9b669d1 (bundle rebuilt; log data/logs/326/) | holds: both on the branch with those subjects; the log exists in the worktree's data/logs/326/ |
| P5 | planning/active/task_plan.md Phase 1 | "bundle rebuilt, every other value identical"; "the unused 'being built' class dropped from the registry, caption and legend" | holds: only `baseline` added and `provenance$commit` changed; `building` absent everywhere (grep) |

Rows checked: 56 (round 4's 53, N1 now the rewritten sentence, plus 3 added: T1, P4, P5).
Rows holding: 54.
Rows wrong: 0.
Rows replaced (not counted as holding): 2 (A25, R3, by round 3's fixes).
Sentences added to the table: 3 (T1, P4, P5).
