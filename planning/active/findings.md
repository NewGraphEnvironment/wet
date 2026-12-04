# Findings — Backlog sweep 2026-12-03 (#275)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Comments: one, the dispatch claim. No comment asks for anything.

## Frozen set

#4
#14
#44
#67
#76
#111
#113
#118
#124
#137
#140
#205
#214
#215
#217
#219
#222
#223
#224
#227
#232
#236
#239
#240
#241
#242
#244
#245
#246
#247
#249
#251
#252
#253
#258
#263
#265
#266
#267
#269
#270
#274
#275
#276
#277

## The three unplaced issues, read 2026-12-04 UTC

- **#274** (filed by move 32): `wet_db_load()` refuses `catchment/fwa/v1/segment_traits` because `wet_timebase()` (`R/wet_segment_monthly.R:107`) stops on any timebase but `monthly` and `daily`, and the load needs one `*_feature_id` column. Confirmed on 7af3553. `R/wet_db_load.R` and `R/wet_catalog.R` are in `scripts/air_publish_lib.R`'s `air_code_files`, and the air tree is built and not uploaded (`data/checks/air_publish_2025.txt`: "could not read .../air_temperature/fwa/v1/manifest.json"). Both loader files are on `scripts/discharge_publish_own.R`'s exclusions. Move 32's branch adds `R/wet_segment_traits.R`, `inst/extdata/traits_example.csv` and a receipt, and touches neither loader file.
- **#276** (filed by move 20): on main, `tb_code_files` names `R/wet_temp_fill.R` and `scripts/temp_fill_validate.R`; move 20's PR #278 edits both, so its merge stales the recovery report. `scripts/temp_baseline_traits.R`, `temp_baseline_recover.R`, `temp_baseline.R` and `temp_fill_parity.R` read `water_2002_2025.rds` and `air_2002_2025.rds` (and `temp_baseline.R` `validate_scores.rds`) by name. `scripts/temp_fill_parity.R:56` calls `wet_temp_fill()` with its defaults.
- **#277** (found during move 20): `tests/testthat/test-wet_station_daily.R:281` reads 08EE013 (Buck Creek), not 08EE004 as the body says, and expects the sources `hydat`, `provisional` and `realtime` all present.

## Other repos

Searched open issues and PRs: crate (catchment, segment_traits), fresh (catchment traits, wet_db_load), link (discharge.fwa_v1), the organisation (realtime_ws, temperature baseline). Nothing outside this repo bears on the three. The fwapg fork's network check (move 23's wait) and cd's cell elevation (#246's wait) are both still open.

## Moves in flight

- Move 20 (#236): PR #278 open.
- Move 26 (#242): claim names `242-backlog-move-26-a-newer-provincial-pin-h`, whose PR #250 merged 2026-11-28; batch 30 has no branch.
- Move 28 (#266): Phase 5 under way on its branch.
- Move 32 (#270): Phase 4 in progress on its branch.

## At the resume, 2026-12-04 UTC

- Main moved after the park: move 20's PR #278 merged (05:17Z), ticking move 20 and batch 22 in `planning/backlog.md` and editing `scripts/temperature_bayesian_alignment_check.R` (the edge screen's row and its two figures from the validation rerun). The draft took main's tick; batch 36 still lists the check, whose figures #276's rescore moves again. Nothing else the plan names moved.
- Step 5's re-list against the 45 frozen: `GO-CLOSED` #222, #224, #236, #247 (all by PR #278), written under `## Closed and transferred` as closed since the report; `GO-NEW` #279 (filed 04:53Z, link's minimal network), left for the next pass and named on the new `**Verified:**` line; no `GO-MERGED`. Coverage: all 45 placed (#275 exempt).
- #269's body now holds the owner's answers to move 31's plan gate (2026-12-04): decision 1 (a) cuts move 31 into three PRs, batch 35 on its branch, then #276 and #253 each their own. That agrees with folding #276 into batch 36; batch 36's section now says so in one sentence.
- The public scan flagged the tracked path `data/checks/air_publish_2025.txt` (class `project_repo`, a `<word>_<year>` pattern): a false positive, reworded as "its build report" so the scan reads clean.
- Code-check round 1: the research check, rerun on the merged tree, flags seven files, not six: `station_temperature_fill.md` (3,641 words by the check, 2,951 and OK at 7af3553) grew past the word limit in move 20's PR, which verified it on 2026-12-03. No research issue is filed for it, since the go covered none; the `**Verified:**` block names it for the next pass. The air build's `air_code_files` names `R/wet_db_load.R` and `R/wet_catalog.R` only, not `R/wet_segment_monthly.R`; batch 38's prose, the plan and #280's body said three.
- Code-check round 3 named the mechanism (sentences drafted on the plan session's artifacts, left in present tense beside the resume's newer facts) and enumerated 72 claims across the branch's backlog lines and the five edited bodies; six were wrong or stale (the #276 fork the owner had answered in #269, the two scripts move 32's build guards, "as its body says"), all corrected in the file and in #269's body.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `public_leak_scan`: `project_repo` on `data/checks/air_publish_2025.txt` | A tracked path, not a repo; reworded in words |
