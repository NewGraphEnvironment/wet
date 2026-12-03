# Findings — Backlog move 12: Research files around the current state (#189)

## Issue context

#189 is move 12; four of its five files landed in PR #262. The remaining member is #261 (spec in its body, read at the plan: `## Method, as #189 used it` and `## The pass`). #181 is closed as superseded. Owner decisions in #189's body: 2026-11-27 (water_balance_method.md split to #261) and 2026-11-28 (#181 closed; #189 stays open with #261 as its one member).

## At the plan (origin/main 1afc90d4)

- `research/water_balance_method.md`: 17,681 words by `wc`; soul's `research_check.sh`: words=16210 sections=16 verified=2026-11-13, flags `words` and `sections`.
- Section 0 headings: Inputs; Stations; Choices where the paper is silent; Skill with CGIAR AET (#11); Refit on HYDAT 2026-07-17 (#43); The ET experiment (#15); MOD16 (#18); Reproducing #15 and #18; The AET re-decided (#81); The AET incumbent since #89; Accepting the next refit (#83); dry interior (#45), plateau precipitation (#50), gauge side (#53); snow predictors (#16); daily shape (#70); donor shares (#102); main-stem gate (#47); BC Water Tools; Follow-ups. Sections 1–7: paper read against the build.
- #257 (TerraClimate/isolines) merged, and #199's verdict landed in the file, since #261 was written.
- PR #262's archive (`planning/archive/2026-11-issue-189-research-around-current-state/`) holds `numbers_check.py` and the table format to follow.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Spec: #261 body (copied at the plan, 2026-12-02)

**If we do it:** `research/water_balance_method.md` reads as what is true now about the open water balance, each number checked against its report. **If we never do:** readers replay a section 0 that grew one subsection per issue, with some present-tense figures that its own current reports no longer give.

Split from #189 (backlog move 12) at its owner decision of 2026-11-27: this one file is more than one pull request's work beside the other four, and it needs a stronger builder than that move's model. It is the part of #181 that #189's pull request does not do (`research/chinook_sites.md`, #181's other file, lands there). Left out of `planning/backlog.md` for the next `/backlog-sweep` to place. Wait for #257 to merge first: it edits this file.

## What is known

Measured 2026-11-27 at wet f1c698d3 (soul's `research_check.sh`): 16,109 prose words, 16 issue-headed sections, Verified 2026-11-13. Section 0 is about 12,500 words and sections 1–7 about 3,600. The nested-selection figure reads 32.5 % where `data/checks/wb_aet_compare_20260717.txt` (lines 29, 40, 47, 48) gives 30.7 %.

## Method, as #189 used it

- **No file is split, and the cited anchors stay.** In `research/water_balance_method.md` the headings `## 0.` and `## 7.`
  with their numbered items, and the subsection name "Accepting the next refit", stay. `scripts/wb_cv_lib.R`,
  `scripts/wb_gate_rule.R` and `scripts/wb_aet_compare.R` are hashed by `scripts/wb_score_md5.R` and cite section 0 or
  "section 7 item 3" (the latter also printed into a report); `scripts/wb_fit_accept.R`'s header cites "Accepting the next
  refit". **No file under `R/`, `scripts/`, `inst/`, `data/` or `data-raw/` is edited.**
- **soul's `research_check.sh` is a measure, not a target.** The aim is no `sections` flag and no `age` flag on a file whose
  claims were re-read. The `words` line (3,000) may stay flagged: sections 1–7 of `water_balance_method.md` alone were
  3,578 prose words on 2026-11-27 (a count of every non-table word). Known facts are not dropped to clear it. What this
  file says about that threshold goes in the archive README (#181 asks for the record that refines the rule).
- **No rerun and no PCIC request.** Claims are checked against tracked reports, committed logs, tracked bundles, code as
  it stands, and read-only reads that write no repo file (a HYDAT or fwapg query, an anonymous GET of wet's own bucket or
  water-temp-bc's). A claim only a rerun can check says it was not re-run and keeps its old date (#206's rule). **Do not run** `scripts/mad_parity.R` or `scripts/mad_basin.R` (they call PCIC fetch functions, which request
  on a cache miss, and PCIC's robots.txt disallows the data path), nor `scripts/discharge_publish.R`, any
  `scripts/departure_*` or `scripts/station_departure.R`, or any `data-raw/` script (they write reports, bundles or
  published output).
- **Dates stay per section.** A section whose claims were not all re-read (the paper in sections 1-7, database timings,
  the parity tables) carries its own older **Verified:** line, and the file's header says what the new date covers.
  `research_check.sh` reads only the first date on the first `**Verified:**` line.
- **At most two headings per file may name an issue** (three or more is the `sections` flag). In
  `water_balance_method.md` those are `## 0. As built in wet (#11)...` and "Reproducing #15 and #18"
  (`station_snap.md` cites it); "Accepting the next refit" and every other heading drop their numbers.
- **Where moved narrative goes.** To the `README.md` of the archive of the issue it came from (an issue carried by a move's
  PR goes to that PR's archive; where an issue has two directories, as #7 and #27 do, the one whose README covers the
  moved text, named in `findings.md`). Text goes under `## From research/<file>.md (moved by #189)`, verbatim, and only
  what the archive does not already say. Relative links inside a moved block may be re-pathed; old section names quoted in
  archive history or in moved blocks are not rewritten. Only archive `README.md` files are edited; dated review files, plans and findings stay as written.
- **How a file is checked.** Two tables in `findings.md`, and the script only helps them. (1) A claim-by-source row for
  **every number the new file keeps, unchanged ones included**: the claim, the report line (or query), the build or
  commit that source names, agrees or disagrees. A stale number carried over unchanged is what this catches. (2) A
  ledger of every paragraph and bullet of the old file, numbers or not: kept, moved to X, already in X (quote the line),
  or dropped with the reason. A verdict, limit or attribution is lost without any number leaving.

## The pass

- [ ] Section 0 around what ships, in this order: the provenance line (short); inputs; stations; method choices; the AET and how it is chosen (the incumbent rule, decision files); the gate; pooled zones; monthly shares (snow predictors, donor); the daily shape; skill of the shipped fit (HYDAT 2026-07-17); accepting the next refit; routed PCIC against the balance and the segment pick; the dry-interior diagnosis (#45, #50, #53 as one verdict with what remains open); reproducing #15 and #18; what it says about the BC Water Tools; follow-ups
- [ ] Known to disagree: the nested selection reads 32.5 % against 30.7 % shipped for stage 1, stage 2, "`cfu` alone" and the rescore on the shipped fit, and the BC Water Tools verdict builds on it. `data/checks/wb_aet_compare_20260717.txt` lines 29, 40, 47 and 48 give 30.7 for all, since #47's gate. Quote the current report; keep 32.5 only where dated as before #47 (a registered rule's disclosure). "`cfu` is the only variant kept by the override" is retired too. "The selected number is optimistic by about a point" and "32.3 % is the honest estimate" are the 2025-10-14 fit's: do not carry them as current
- [ ] Give every bullet under the #11 heading its own destination before moving anything. Current facts there: "Zone steps" (section 7 item 9, #199, `wb_runoff_annual.png`), "No output" (22,041 watersheds, `wb_output_20260717.txt`), the definition of pooled zones, Chapman's published figures. "Large rivers are good" is 2025-fit text: rewrite from the shipped report or move it
- [ ] **Keep PCIC's gridded run through fwapg in section 0** (the older-annual-table comparison at the 178 gauges). `scripts/pcic_coverage.R`, `data/checks/pcic_coverage_20260717.txt` and `pcic_scenarios.md` say section 0 is its only record: it is not a superseded comparison
- [ ] The routed-PCIC and per-segment-pick statements sit today under "Skill with CGIAR AET, as built in #11", a superseded heading: give them their own subsection before the #11 table and its commentary move to the #11 archive README
- [ ] Superseded results move to their archives: the #11 skill table, the 2025-10-14 fit's figures, the fold counts from before #89, the 1951–2012 and fwapg 7c30f58 comparisons, the retired override. A registered rule's text, a verdict and a disclosed limit stay
- [ ] Check every kept number against its tracked report (`data/checks/wb_*.txt`, `stations_wb.txt`, `climr_eccc.txt`, `pcic_routed_compare_20260717.txt`, `segment_output_20260717.txt`). Read the shipped fit's reports, not the unsuffixed 2025-10-14 ones, for any present-tense claim. A number with no tracked report (the #58 Prince George gauges, the #89 sandbox, side-channel sample counts, reprojection errors) names the commit or archive that made it, or moves there
- [ ] Re-read each follow-up against its issue's state (on 2026-11-27: #14, #76 and #199 open, #85 and #176 closed; #76 reads done in code while open, so say that and do not call it closed) and `monthly_error.md`'s current small-basin verdict
- [ ] Sections 1–7 (the paper read against the build) keep their numbering. Revise only statements about what wet does that are no longer true, and say in the header what was and was not re-read: the paper itself is re-read only where a claim is in doubt
- [ ] For each citation of this file by a script, report or article, confirm the cited **claim** is still under that anchor: `scripts/wb_cv_lib.R`, `wb_fit_accept.R`, `wb_gate_rule.R`, `wb_aet_compare.R` (section 7 item 3), `departure_pcic.R` (PCIC's calibration gauges unpublished), `pcic_coverage.R`, `discharge_publish_lib.R`, the interior-plateau comment in `vignettes/segment-discharge.Rmd`
- [ ] Run `numbers_check.py`, complete the two tables, commit
- [ ] Fix links, revise its row in `research/README.md`, run soul's `research_check.sh`, and record words before and after, each number that disagreed (with whose error it was) and what the pass says about the revise-in-place rule #181 tests

`planning/archive/` for #189 holds its `numbers_check.py` (candidate finder: numbers that left or appeared), the claim-by-source tables and the ledgers for the four files it did.

Relates to #181, #189.
