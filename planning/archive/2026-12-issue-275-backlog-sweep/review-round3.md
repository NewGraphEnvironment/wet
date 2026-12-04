## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped), and "Documentation Staleness"; the other 24 H3s not read (none names a tool or shape a `planning/`-only diff uses).
- code-check-r.md: no heading read (136 not read): the diff holds no R code.
- code-check-shell.md: no heading read (77 not read): the diff holds no shell code. The Resume block is the standard park template, and it is not run here.
- code-check-spatial.md: no heading read (101 not read): no spatial code.

Checked against: the branch tree at 2e1dab97 (origin/main 72ce51af after `git fetch`); `git show 7af3553:` for the plan-time tree; move 32's branch (origin/270-…, f1dc47b3) and move 31's branch (origin/269-…, adb5e2ee); GitHub as read on 2026-12-04, meaning the five bodies fetched again and compared with the `.live.md` copies (all five identical), the edit history of #269's body (GraphQL `userContentEdits`), issue states and timestamps, the files of PR #278 and the merge times of PRs #250 and #278, fwapg#19 and cd#161; the live air and discharge manifests (HTTP 403 and 200); the parser (`list`, `lanes`, and `unplaced` fed the 43 issues open now); and `research_check.sh` on the branch tree.

## Mechanism

Each earlier finding is a statement drafted at the plan session that was still in the file after the resume. The plan session read the tree at 7af3553, the issue bodies before their edits, and #269 before its 11:00Z edit; the merge and the counting tool are the other two artifacts. At the resume, main moved, PR #278 merged, Phase 2 corrected #274's and #277's bodies, and the owner answered move 31's plan gate in #269 (11:00:56Z). The resume met these new facts by **adding** sentences (the closed-since-the-report lines, the seventh research flag, "Move 31's plan gate … cut the move into three pull requests"). It did not take each older statement in the same block or section and check it again against the new state. So a sentence written from the earlier artifact sits beside a sentence written from the later one, in present tense. The round 2 instance has the same shape one level down: a number taken by one tool (`wc -w` at 7af3553) was set beside a number taken by another (the check's prose count on the merged tree).

The enumeration below takes every `+` line of `planning/backlog.md` in `git diff origin/main...HEAD`, every sentence added in the `<N>.orig.md` → `<N>.live.md` diff for #242, #269, #274 and #277, and all of #280. Each row is measured against the artifact the sentence is about, as it stands now.

## Enumeration

| location | claim | measured against | verdict |
|---|---|---|---|
| backlog.md:69 | Verified 2026-12-04 against 45 open issues | issues open at 04:50Z on 12-04, rebuilt from created and closed times (45), compared with findings.md's frozen set | holds (identical sets; #279 was filed 04:53Z, after the read) |
| backlog.md:69-70 | the unplaced three: #274 filed by move 32; #276 and #277 filed by move 20 | bodies of #274, #276, #277 | holds for #274 and #276. #277 says "Found during move 20", and task_plan says it was not split from move 20. Loose but harmless: move 20 is done |
| backlog.md:71 | read against the tree at 7af3553 | progress.md resume block, findings.md | holds |
| backlog.md:71 | `wet_timebase()` in `R/wet_segment_monthly.R` stops on any timebase but monthly and daily | R/wet_segment_monthly.R:107-113 (HEAD and 7af3553) | holds |
| backlog.md:72 | `tb_code_files` names `R/wet_temp_fill.R` and `scripts/temp_fill_validate.R`, which PR #278 edits | scripts/temp_baseline_lib.R:322-324; PR #278 file list | holds |
| backlog.md:72-73 | the baseline scripts and `temp_fill_parity.R` read the October caches by name | grep: temp_baseline_recover.R:157-158, temp_baseline.R:119-120,192, temp_baseline_traits.R:51-52, temp_fill_parity.R:32-33 | holds |
| backlog.md:73-74 | the live test reads 08EE013, Buck Creek, "not 08EE004 as its body says" | test-wet_station_daily.R:290; #277's live body | **wrong in the present tense**: the body was corrected in Phase 2 and now says 08EE013, naming 08EE004 only as an earlier copy (Finding 2) |
| backlog.md:74 | expects all three sources | test-wet_station_daily.R:291 | holds |
| backlog.md:75 | move 26's claim names the branch of its first PR, merged 2026-11-28 (PR #250) | #242's claim comment; PR #250 headRef and mergedAt 2026-11-28T01:46Z | holds |
| backlog.md:75 | batch 30 has no branch yet | `git ls-remote --heads origin` | holds (only the first PR's branch) |
| backlog.md:76 | moves 28 and 32 in flight | origin branches 266-…, 270-…; issues open | holds (branches only; no open PR) |
| backlog.md:76 | PR #278 edits `R/wet_temp_fill.R`, which move 32's build guards | PR #278 files; `trait_code_files` (segment_traits_lib.R:187-193 on move 32) | holds |
| backlog.md:77 | PR #278 merged 2026-12-04, closing #222, #224, #236, #247 | PR #278 mergedAt 05:17:04Z, closingIssuesReferences; issue closed_at 05:17Z | holds |
| backlog.md:77-78 | air tree built and not uploaded; its build report cannot read its live manifest | data/checks/air_publish_2025.txt:358-359; live manifest answers 403 | holds |
| backlog.md:78 | #274's edit to `R/wet_db_load.R` meets it | air_code_files (air_publish_lib.R:29-33) | holds |
| backlog.md:78 | research check flags seven files | `research_check.sh` on HEAD | holds (the seven named) |
| backlog.md:79 | `water_balance_method.md` flagged by words alone, consolidated by move 12, verified 2026-12-03 | check output (FLAG words, 13544); file header | holds |
| backlog.md:80 | `runoff_prior_art.md` flagged by age, is #265's in batch 33 | check (FLAG age); #265 open; Order row 33 | holds |
| backlog.md:80-81 | chinook_sites, discharge_publish, station_sources, temperature_bayesian_alignment flagged by words alone, as the last pass found | check output; backlog.md:50-62 (the 12-02 block) | holds |
| backlog.md:81-82 | `station_temperature_fill.md`, by words, grown by PR #278 and verified by it 2026-12-03 | check (FLAG words 3641); PR #278 files; header "Verified: 2026-12-03" | holds |
| backlog.md:84-85 | nothing in other repos bears on the three; the network check move 23 waits on and cd's cell elevation are open | fwapg#19 open; cd#161 open; org search not re-run | holds for the two states; the org search is not checkable here (not re-run) |
| backlog.md:85 | #279 filed since the report | #279 created 04:53Z, not in the frozen set | holds |
| backlog.md:132 | Moves 26: batch 30, 2 issues | Order row 30: #227, #277 | holds (batch 29 left off as on main) |
| backlog.md:137 | Moves 31: batches 35 and 36, 3 issues | #251; #276 and #253 | holds |
| backlog.md:139 | Moves 33: #280, batch 38, 1 issue, lane O, waits on 32 | parser `list`; #280 open with that title | holds |
| backlog.md:177 | Order 30: #227, #277, 2; both edit the station-flow test file | batch 30 Touches; #277 body | holds |
| backlog.md:183 | Order 36: #276, #253, 2; gate lists "#276 shipped ahead of batch 35's hand fetch or with it" | #269's body "### Answered at the plan gate, 2026-12-04", decision 1: a; move 31's task_plan, Open decision 1 (a) | **stale**: the owner's answer of 11:00Z settles this as #276 in its own pull request, which "can start now" (Finding 1) |
| backlog.md:185 | Order 38: the table's key; after both trees' uploads or rerun both builds | air_code_files; trait_code_files | holds |
| backlog.md:540-541 | move 31 reruns the recovery and scores on the screened fill (#276), the path the kriging is scored through | #276's body ("#223's kriging is scored through the same path") | holds |
| backlog.md:599 | batch 30's heading matches #242's heading and the Order row | #242's live body | holds |
| backlog.md:604-608 | #277: the live test of the chain (08EE013) fails on a day real-time holds nothing past the archive; asserts chaining, skips with reason, the `max(d$date)` expectation too; an offline test | #277's live body; test-wet_station_daily.R:281-294 | holds |
| backlog.md:608-609 | found during move 20, which does not touch station flow; #227 edits the same test file | PR #278 files (no station file); batch 30 Touches | holds |
| backlog.md:692 | batch 36 heading | #269's live body heading | holds |
| backlog.md:696-698 | #276 reruns frame, recovery, scores on move 20's fill; points the baseline scripts and parity at the validation caches; until then `temp_baseline.R` refuses | #276's body; tb_code_files; PR #278 left temp_baseline_recover.txt unchanged | holds |
| backlog.md:698-699 | #276 was filed by move 20 and joins another move; it reads no logger series | #276's body ("From move 20") | holds |
| backlog.md:700-701 | "The baseline scripts it edits, and the frame it rebuilds, are what move 32's catchment build reads and guards" | trait_code_files on move 32; scripts/segment_traits.R:50,168 (sources temp_baseline_lib.R; `tb_frame_read`) | **partly wrong**: of the scripts #276 names, only `temp_baseline_traits.R` (and `temp_baseline_lib.R`, in Touches) are guarded. `temp_baseline_recover.R`, `temp_baseline.R` and `temp_fill_parity.R` are not. The frame is read. The conclusion holds (Finding 3) |
| backlog.md:702 | the rescore moves figures the Bayesian check holds | temperature_bayesian_alignment_check.R:161-162 (reads data/checks/temp_baseline.txt) | holds |
| backlog.md:703 | move 31's plan gate (2026-12-04) cut the move into three PRs: batch 35, then #276 and #253 | #269's body answer 1: a, edited 2026-12-04T11:00:56Z; move 31's Open decision 1 (a) | holds |
| backlog.md:711 (Touches) | 15 paths exist | file test on HEAD | holds (all present) |
| backlog.md:713-718 (Gate) | "Amendment 3" | scripts/temp_baseline.R:9,12 (Amendments 1 and 2) | holds (the next number) |
| backlog.md:713-715 (Gate) | "#276 shipped first … or with it" offered as a fork | #269's answer 1: a | **stale** (Finding 1) |
| backlog.md:714-715 | batch 35 edits `R/wet_temp_daily.R`; it is not in the recovery's code list now | batch 35 Touches (backlog.md:688); tb_code_files | holds (conditional) |
| backlog.md:729 | the loader is #274's, batch 38 | move 32's diff against main touches no loader file | holds |
| backlog.md:737-739 | `catchment.fwa_v1_segment_traits` as `wet_dataset_table()` derives it; load record in `catchment.wet_load` | `wet_dataset_table()` run (schema catchment, table fwa_v1_segment_traits); `wet_load_record(conn, tbl[["schema"]], …)` at R/wet_db_load.R:148 | holds |
| backlog.md:739-740 | keyed on the unit word; the tests rename the dataset's first part | test-wet_db_load.R:11 (`sub("^discharge/", …)`) | holds |
| backlog.md:742 | called `wet_db_load(conn, catalog, dataset, ...)` | R/wet_db_load.R:67 | holds |
| backlog.md:742-743 | a second load replaces, row count and load rows unchanged | R/wet_db_load.R:131 (DELETE by scenario), :232 (load record DELETE) | holds (as current behaviour) |
| backlog.md:743-744 | move 32's test that the loader refuses this dataset; the roxygen says "published discharge" and a key with a time column | test-wet_segment_traits.R:66-69 on move 32; R/wet_db_load.R:1,20-21 | holds |
| backlog.md:744-745 | the sentence move 32 writes in CLAUDE.md | move 32's branch | not checkable (not yet written on its branch) |
| backlog.md:747-748 | db_load and catalog in the air list; all three in the catchment list | air_publish_lib.R:29-33; segment_traits_lib.R:187-193 | holds |
| backlog.md:749 | all three on the discharge publish guard's exclusions | scripts/discharge_publish_own.R:15,21 | holds |
| backlog.md:751 (Touches) | five paths | HEAD (four) and move 32's branch (test-wet_segment_traits.R) | holds |
| backlog.md:770 | #214 worked through moves 19 to 24 and 31 to 33 | Moves table | holds |
| backlog.md:783-786 | #236, #224, #222, #247 closed by PR #278 (batch 22), each with its reason | issue states, titles, closed_at; Moves row 20 | holds |
| #242 heading | batch 30 heading with the live chaining test | backlog.md:599 | holds |
| #242 Why here | live test (08EE013) in the same test file; offline test | test file; #277 | holds |
| #242 table | #277's title | the issue | holds |
| #269 heading, table | batch 36 heading; #276's title | backlog; the issue | holds |
| #269 Why here | #276 reruns …; refuses until then; ships ahead of the hand fetch | as backlog.md:696-699 | holds |
| #269 Why here | "The scripts it edits and the frame it rebuilds are what move 32's catchment build reads and guards" | as backlog.md:700 | **partly wrong** (Finding 3) |
| #269 Touches | additions exist | file test | holds |
| #269 Decided at the gate | "#276 shipped first or with batch 35" | the same body's "### Answered at the plan gate, 2026-12-04", 1: a | **stale, and contradicts its own body** (Finding 1) |
| #274 approach | `catchment.wet_load` records each part, as `discharge.wet_load` does; the record in the table's own schema | R/wet_db_load.R:30-31,148,221-222 | holds |
| #274 approach | the catchment code list names the three loader files | trait_code_files | holds |
| #274 Done when | signature with `catalog`; table name; replace semantics | R/wet_db_load.R:67,131,232; `wet_dataset_table()` | holds |
| #277 Problem | 08EE013; an earlier copy named 08EE004 | test file:290; 277.orig.md | holds |
| #277 Problem | `expect_setequal()` at line 291; `expect_gt(max(d$date), Sys.Date() - 10)` at line 293 | test-wet_station_daily.R:291,293 on HEAD (file unchanged since 0fcb7462) | holds |
| #277 approach, Done when | skip with reason, `max(d$date)` with it; offline test on stand-ins | not a measured fact (a spec) | not checkable (a spec) |
| #280 opening | read through `wet_segment_traits()` or duckdb only | R/wet_segment_traits.R on move 32 | holds |
| #280 Order | starts once move 32 merges; move 32 publishes the dataset, reader and example tree | move 32's branch (`wet_traits_example`, test-wet_segment_traits.R:1) | holds |
| #280 batch 38 | the same claims as backlog.md:737-749 | as above | holds |
| #280 Touches, gate, table | the same as batch 38; #274's title | backlog; the issue | holds |

## Findings

- **[severity: fragile]** planning/backlog.md:183 (Order row 36, gate cell), planning/backlog.md:713-715 (batch 36's Gate) and #269's live body (batch 36, "**Decided at the gate:**"). All three still offer "#276 shipped ahead of batch 35's hand fetch, or with it" (#269: "#276 shipped first or with batch 35") as a fork for move 31's gate. The owner answered that gate in #269's body at 2026-12-04T11:00:56Z (GraphQL edit history), with "1 How the move is cut … : a". Decision 1 (a) on move 31's branch reads: #276 "built under #276 as its own pull request, which can start now; #253 follows both". That settles shipping #276 in batch 35's pull request ("with it") against shipping it first. The resume saw the answer (findings.md: "That agrees with folding #276 into batch 36; batch 36's section now says so in one sentence") and added backlog.md:703, but left the gate cell, the Order row and #269's gate line as drafted at 7af3553. #269's body now contradicts itself: the gate line offers what its own Decisions subsection has answered. A builder or the coordinator reading the gate list as what is still open would ask the owner again, or take "with it" and fold #276 into batch 35's pull request against the recorded answer. The conditional "(batch 35 first if `R/wet_temp_daily.R` joins the recovery's code list)" can stay as an ordering note. The fork itself should be dropped from both gates and the Order cell. The same holds for "the gauge pool rescored under the rule as registered, or under a dated Amendment 3", but more weakly, because move 31's mechanism decision 4 ("The rerun changes the inputs … and nothing in the rule") leans to "as registered" without the owner's answer on it.
  - **Rule:** code-check.md "Written data outlives the fix"; code-check.md "The probe is broken before the world is" ("Fetch the authoritative copy of anything a claim rests on")

- **[severity: fragile]** planning/backlog.md:73-74 (the new `**Verified:**` block). "#277: the live test … reads 08EE013, Buck Creek, not 08EE004 as its body says" is present tense about a body that Phase 2 corrected (#277 now names 08EE013, and names 08EE004 only as "an earlier copy of this body"). Round 1 judged this line a dated provenance record. The block's own anchor says only "each premise read against the tree at 7af3553", which dates the tree, not the body. The next pass reads this block as provenance and will find a discrepancy that no longer exists. The fix is one word, "as its body said".
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/backlog.md:700-701 (batch 36) and #269's live body (batch 36, "**Why here:**"). "The baseline scripts it edits, and the frame it rebuilds, are what move 32's catchment build reads and guards" overstates code-list membership. This is the same shape as round 1's air-list finding. Move 32's `trait_code_files` (scripts/segment_traits_lib.R:187-193 on its branch) holds `scripts/temp_baseline_traits.R` and `scripts/temp_baseline_lib.R`. It does not hold `scripts/temp_baseline_recover.R`, `scripts/temp_baseline.R` or `scripts/temp_fill_parity.R`, three of the four scripts #276 edits. The frame is read (`tb_frame_read`, scripts/segment_traits.R:168). The conclusion ("landing it before that tree's upload refuses the upload") still holds, because #276 edits `temp_baseline_traits.R`. A builder could still believe that an edit to `temp_baseline.R` or `temp_fill_parity.R` alone stales the catchment tree, or plan the upload order around files the guard does not read. Name the two guarded scripts instead.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Not flagged: review-plan.md item 8's `temperature_bayesian_alignment_check.R:159` now sits at line 162 after the merge. The item is anchored "against the tree at 7af3553" and is the plan session's record. progress.md's 2026-12-03 entry says "parked 2026-12-03", and its Resume block says "parked 2026-12-04". Both are in the plan session's record, which the brief keeps, and no builder acts on the difference. #242's and #269's issue titles were not updated to match the reworded batch headings and Moves rows. This was already true of #242 before the pass, and the titles state no fact.

index, diff and changed files read from file

## Triage (the session, after this round)

The six rows marked wrong or stale are corrected and re-measured: backlog.md:73-74 now reads "as its body said" (#277's live body names 08EE013); the #276 fork in Order row 36, batch 36's Gate and #269's "Decided at the gate" now records the owner's answer (decision 1 (a) in #269: #276 its own pull request, which can start now); backlog.md:700-701 and #269's "Why here" now name the two baseline scripts move 32's `trait_code_files` holds (`scripts/temp_baseline_traits.R`, `scripts/temp_baseline_lib.R`, read on origin/270-backlog-move-32-catchment-traits-per-seg). #269's body was unchanged since its snapshot before the edit, and `members_check.sh --list` still reads #276 and #253 under batch 36. `backlog_moves.sh list` parses the file; `lanes` prints only the accepted 23/31 CLASH. The other 66 rows hold or are not checkable as the table says.
