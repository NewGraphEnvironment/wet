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

## Phase 1: before (2026-12-03, after merging origin/main at 13c53e4a)

- `research/water_balance_method.md` unchanged on main since the plan (only `planning/backlog.md` moved: move 12 relabelled "the water balance file (1 issue)", model opus). soul `research_check.sh` (soul ad99b597): `words=16210 sections=16 verified=2026-11-13 FLAG words sections`; 17,681 words by `wc`, 820 lines.
- `numbers_check.py` copied to `planning/active/numbers_check.py` (unchanged); it compares origin/main's text with the tree's.
- Issue #189 read: OWNER, no "Answered at the plan gate" subsection, no open decisions.

## Destination map (moved blocks, by origin/main line numbers of the old file)

Each goes under `## From research/water_balance_method.md (moved by #189)` in the archive README named, verbatim, dedented by its first line's indent (a nested bullet would otherwise render as code). No issue in the list lacked an archive in the end: #47's gate text stays in the file, and the #14 and #44 lines are follow-ups, not moved blocks.

| old lines | block | archive README | why there |
|---|---|---|---|
| 44–60 | #11 skill table, pooled-zone paragraph | #11 | the README has some cells; LOO, in-sample per column and forced-other rows were not there |
| 68–69 | Chapman comparable 22.6 %; error concentrated (59 %, +56 to +234 %, Greata 746/281) | #11 | not there |
| 116–119 | "Large rivers are good" (2025-fit ratios) | #11 | README had Hope only |
| 161–168, 174–183, 185–197, 205–208 | #15 table (ω = 3.5 row, raw column), zone table (zone 17), river cost table, "Still unresolved" candidates | #15 | each lacked in the README |
| 232–239, 243–248 | #18 table (raw headwater), result line (5.1 and 3.4 points), zone table | #18 | README had zone 24 only |
| 130, 132–135, 139 | #43: "adds no years", gate fails by 0.03 with the 209/218 explanation, shipped rivers | #43 | partly there; these bullets were not |
| 292–306 | #81: as-shipped scoring paragraph, table with 2025 brackets, override sentence, stage 1 bullet (07a4c09) | #81 | README had headwater only |
| 327 | #89's Disclosed paragraph as registered (32.5 %) | #89 | the paragraph is reworded in the file now that the report reads 30.7 % |
| 70–76 | Prince George block (1.23, 1951–2012 per-gauge, older table) | #58 | not there |
| 85 | "Superseded: #39's scoring ... 18 large-river gauges 14.0 %" | #39 (`2026-10-issue-39-segment-article`) | the 14.0 % was nowhere; #43's README has the 183-gauge pair |
| 86, 99, 103, 106 | article's 26.8 % Nechako sentence; pick at gauges on 7c30f58 and 1951–2012; 7c30f58 province counts; Nechako flip shares and outlet counts | #163 | 59,206 and 24.2 % were there, the rest not |
| 104, 111 | 1951–2012 pick counts; 0.93–1.02 monthly sum on 1951–2012 | #103 | not there |
| 529, 532–535 | #70 result and bullets with the regression-month brackets | #70 | README had 0.971, 0.777, 0.849 only |
| 569, 571 | #102: daily shape rerun bullet; published bullet (08EE003 +379/+470 %) | #102 | not there |
| 504–516, 520, 595 | #16 table with the 2025-10-14 column; annual-did-not-move bullet naming the override; "published with #77, build acb820f" | #16 | the 2025 monthly-flow and Liard cells and acb820f were not there |

## Ledger of the old file (origin/main 13c53e4a)

| old paragraph or bullet | disposition |
|---|---|
| Verified/Issues/Produced/Status line | replaced, shorter; Status now quotes the shipped fit (the 2025-10-14 figures are in the #15 README) |
| Legend | kept |
| Inputs: P and T, three sub-bullets | kept; MAP ratio 1.03 → 1.035 and MAT "about 0" → −0.08 °C read from `climr_eccc.txt` (since #51) |
| Inputs: AET | kept, revised: "monthly shares still use CGIAR's monthly AET" was no longer true (donor shares use no AET since #102) |
| Inputs: zones, snow | kept |
| Stations, three bullets | kept, revised to the shipped report: 309 → 336 snapped, 290 → 315, 93 → 94 folds, 218/72 → 238/77 |
| Choices 2–20 | kept; 9 adds "pooled get no adjustment" and the hard boundary; 13–15 revised (donor ships); 16 kept |
| "Skill with CGIAR AET, as built in #11" heading, intro, table | moved to #11; replaced by "Skill of the shipped fit" (same columns, shipped report) |
| Pooled zones (decided in #43), four bullets | #11 text moved to #11; current definition and #43's test kept in "Pooled zones"; "mildly optimistic" caveat already retired in #43's README |
| What the numbers say: adjustment helps a little, 118/100 | already in #11 README ("with their own zone in the fold (n = 118): 34.1 % → 30.9 %"); replaced by 151/87 from the shipped report |
| Chapman's published figures | kept with shipped in-sample 21.7 % (22.6 % moved to #11) |
| Error concentrated (59 %, +56–234 %, Greata) | moved to #11; rewritten from the shipped report (40.4 %, 42.8 %, 92.8 %) |
| Prince George block | current per-gauge figures kept (they equal the tracked report's lines); 1.23, 1951–2012 figures, older-table pair moved to #58 |
| Routed PCIC closer: table scored, fingerprint history | kept for 5d50cc1; 7c30f58/1951–2012 sums already in #103 ("fingerprint 178918222.786650") and #58 ("sum(round(q,6)) 178035348.248310") |
| Coverage, 290 scores, by basin | kept; "(30.7 on fwapg 7c30f58's build...)" already in #163 ("on the Fraser from 30.7 to 27.2 %") |
| Period bullet | kept; 1951–2012 annual figures already in #103 ("mean abs 24.1 → 24.2 %, bias +0.2 → +1.4 %") |
| 7 far-low gauges | kept; the 11 on 7c30f58 already in #58 ("Eleven gauges sit on segments carrying under 20 %") |
| Against fwapg's older annual table, 178 gauges | kept in section 0 (the only record of PCIC's gridded run, per `pcic_coverage.R`) |
| Not like for like | kept (`departure_pcic.R` cites it) |
| Superseded: #39 | moved to #39 |
| What the article says (26.8 %) | moved to #163; replaced by one line on `pick`'s rule |
| Per-segment: table, pick, why own line (96,431 etc.) | kept; counts not in today's report marked "counted at #57" |
| At the gauges (pick) | kept for 5d50cc1; 7c30f58/1951–2012 figures moved to #163 |
| Province counts | kept; 7c30f58 counts moved to #163, 1951–2012 counts to #103 |
| Flips: Nechako | kept current shares; 7c30f58 shares and outlet counts moved to #163 |
| Flips: GUIC 73 % | kept as 72.7 % (the report's line) |
| Flips by edge type, by order | kept (agree with the report) |
| Definitions: routed annual sum 0.97–1.02 | kept, marked as measured on 7c30f58 at #103; 1951–2012 range moved to #103 |
| Since #103 both 1981–2010 | kept, history sentence already in #103 |
| Projections | kept; "add projection rows when a report needs them" replaced by a pointer to `pcic_scenarios.md` (move 7 decides what scenarios build on) |
| Large rivers are good | moved to #11; rewritten from `wb_output_20260717.txt` and the shipped area class |
| Zone steps | kept verbatim (current, #199/#263) |
| No output | kept, report named |
| Refit on HYDAT 2026-07-17: layout paragraph | kept in section 0's opening |
| Refit: reproduced exactly | kept as one sentence in "Reproducing #15 and #18"; detail already in #43 |
| Refit: adds no years / gate fails / shipped rivers | moved to #43; current facts kept in Stations, The gate, Skill |
| Refit: acceptance 30.90/31.18 | kept in "Accepting the next refit" (its tracked report) |
| Refit: pooled zones on short records | kept in "Pooled zones" |
| ET experiment: question, four variants, MOD16 deferred | kept, merged with MOD16's question into "The annual AET, and how it is chosen" |
| ET experiment: rule (a)–(d) | kept (registered) |
| ET table (2025-10-14) | moved to #15; replaced by the shipped report's table |
| Result, "optimistic by about a point", "32.3 % honest" | already in #15 ("32.3 % headwater ... the honest estimate after selection"); not carried as current |
| Where it helped (2025) | moved to #15; replaced by the shipped report's detail table |
| What it cost (river table) | moved to #15; one sentence kept |
| Who is wrong where: mismatch, lc, tc | kept; lc's zone 17 +345 % → +404.7 % (shipped report) |
| ω = 3.5 | kept with shipped figures (19.0 %, 66.2 %) |
| Still unresolved (candidates) | moved to #15; answered in "The dry interior" |
| Mechanics: one mask, land cover, gap fill | kept; "reproduces #11 byte for byte, 6e-16" already in #15 ("within 5.9e-16") |
| MOD16: produced by, question, mod16/gaps/cmod16 | kept in the AET subsection |
| MOD16 rule | kept (registered); "#15's stage re-run first" precondition already in #81 and #18 |
| MOD16 table, result line | moved to #18; replaced by the shipped report |
| Gap fill does not explain it (200 basins) | already in #18 ("37.5 % against 31.9 %"); replaced by the shipped report's 218 basins |
| (d) strict, cfu alone 33.2 % | already in #18 ("cfu alone scores 33.2 % headwater") |
| MOD16 zone table | moved to #18; shipped values in the detail table |
| Greata 281/419/499/693 | kept (shipped report gives 281, 419, 499; 693 = 743 − 50) |
| MOD16 what it says, attribution | kept |
| MOD16 mechanics: reprojection oracle, tiles, granules | kept; "province run reproduces #15's layers ... row order not stable" already in #18 and fixed by #76 |
| Reproducing #15 and #18 | kept verbatim (cited by `station_snap.md`, `wb_cv_lib.R`, CLAUDE.md) |
| AET re-decided (#81): intro | moved to #81 (it describes the 0.1-point override form) |
| #81 table with 2025 brackets | moved to #81 |
| "cfu is the only variant kept by the override" | moved to #81; retired as current (#47 retired the override) |
| #81 stage 1, 31.5 %, 68/26 | moved to #81 (already there in part) |
| #81 stage 2 (32.5 %) | already in #81 ("Stage 2 kept cfu (nested 32.5 % against 30.7 %)"); shipped report reads 30.7 since #47 |
| Shipped fit unchanged | already in #81 |
| What ships, from now on | kept (decision files) |
| #89: why, rule bullets, rejected | kept, condensed (rule bullets fold into the shared (a)–(d)) |
| #89 Disclosed | rewritten to the current report; the registered paragraph moved to #89 |
| #89 sandbox | already in #89's table |
| #91 run on the shipped fit | already in #91 ("94 of 94 ... nested 32.5 % against cfu as shipped 30.7 %") |
| Accepting the next refit | kept, heading drops "(#83)"; "adjust_override.txt until #47" parenthesis dropped (retired) |
| Dry interior #45: question, reference, verdict table, decomposition table, post hoc, why not settled | kept under "The dry interior" |
| #45 what would decide it, P-correction rule | kept as the verdict's last bullet |
| #50: question, verdict, post hoc, RFC file facts | kept |
| #50 "what would decide it", "cheaper is the gauge side" | dropped: answered by #53, which the section now carries |
| #53: question, HYDAT, how it works, verdict, table, bullets | kept; "Greata Creek (+386 % held out)" figure dropped (no tracked report line gives it; `pcic_routed_compare_20260717.txt` reads +391.4 % for the held-out balance) |
| #53 what is left for zone 24 | kept as the dry interior's verdict |
| Snow predictors (#16): intro, rule, table | kept; the 2025-10-14 column moved to #16, its median quoted |
| Snow: where helps / does not / annual did not move / stored months | kept; "decision files ... the adjustment override" sentence moved to #16 (override retired) |
| Daily shape (#70): intro, rule, result | kept; regression-month brackets moved to #70 |
| Daily shape bullets | kept without brackets (moved to #70) |
| Donor shares (#102): intro, rule, result table, helps, does not, leak | kept |
| Donor: daily shape on new months | merged into the daily shape (0.909 = 0.9091); bullet moved to #102 |
| Donor: what a donor publishes | kept, plus #158's tolerance |
| Donor: published as 8ca2dee | moved to #102 |
| Main-stem gate (#47) | kept as "The gate" |
| BC Water Tools | rewritten from the shipped report: 33/37 % (CGIAR), 28/31 % (cfu), in sample 22 % (were the 2025-10-14 fit's 33/38, 28/31/32 %) |
| Follow-ups #14 | kept |
| Follow-ups #15, #18, #16, #70, #102 (done) | dropped: each is a subsection now; #16's "build acb820f" moved to #16 |
| Follow-up: Budyko annual only | kept in the AET subsection |
| Follow-up: zone 24 | kept as a pointer to "The dry interior" |
| Follow-up: pre-#15 caches | moved into Inputs |
| Follow-up: #76 | kept, open issue, "done in code" |
| Follow-up: small basins (#176, #199) | moved into "The dry interior", "Small basins" |
| Follow-ups: climr note, terra#2195 | kept |
| — | added: #263 (blending refit) as a follow-up |
| Sections 1–7 | kept; a Verified line dated 2026-10-14 added under `## 1.` |
