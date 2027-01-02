# Review of the text on the live build, round 8

## Checklist read

The index whole, and from the full text "Documentation Staleness" and the opening prose of "Mechanisms". The range is documents, planning files and one report line; no code. Read whole: `research/discharge_publish.md`. Searched sentence by sentence for the live build, its digest, commit, counts and dates: the other `research/` files, `README.md`, `NEWS.md` and the project part of `CLAUDE.md`.

index, diff and changed files read from file

## Claims by evidence

Line numbers are at 9981ee50. "Archive README", `progress.md` and `task_plan.md` are those under `planning/archive/2027-01-issue-393-water-balance-refit/`.

| where | claim | evidence | verdict |
|---|---|---|---|
| publish report:74 | 512 of 512 parts identical to live build e482b727, live parts md5 fad07524… | upload log's last report line; digest also the report's `tree parts md5` | holds |
| research/discharge_publish.md:3 | the live manifest and all 760 files read anonymously, 2027-01-02 | 512 parts + 247 fit files + receipt = 760; my own unsigned HEAD of all 760: size and ETag match the live manifest, 0 off; upload log "all verify" | holds |
| research/discharge_publish.md:3 | report list: `discharge_publish_20261019.txt` alone, both daily reports, the rest unchanged | files exist and are tracked | holds |
| research/discharge_publish.md:7 | built 2027-01-01 (UTC), uploaded 2027-01-02 | manifest `built` 2027-01-01T14:28:32Z; objects' Last-Modified 2027-01-02 14:04 to 15:52 UTC | holds |
| research/discharge_publish.md:7 | wet e482b727, segment 84e71f1b, daily 4270ff77 | live manifest `provenance` | holds |
| research/discharge_publish.md:7 | fit 20261019, run 47d09f623f, scoring code 7dd01a12… | live manifest `fit` | holds |
| research/discharge_publish.md:7 | crate 0.29.0, arrow 25.0.1, duckdb 1.5.6 | manifest schemas and receipt; publish report:4 | holds |
| research/discharge_publish.md:7 | a gauge partway up its polygon takes its depth over its own area | research/water_balance_method.md:33 (12 of 315, the main-flow tree's area) | holds |
| research/discharge_publish.md:7 | 303 of the 512 parts changed | md5s of the new manifest against the copy of the earlier one: 303; upload log "303 uploaded" | holds |
| research/discharge_publish.md:9-15 (kept) | 512 parts, 33.43 GB; rows and GB per dataset | summed from the live manifest: 43 / 102,790,688 / 1.161; 24 / 41,904,356 / 0.728; 445 / 2,886,046,240 / 31.537 | holds |
| research/discharge_publish.md:17 | largest part SETN daily balance, 373 MB; 247 fit files, 1.46 GB; digest fad07524… | manifest: 372,937,805 bytes; 247 files, 1.462 GB; publish report:11 | holds |
| research/discharge_publish.md:22 | `wet_balance` is fit 20261019 on run 47d09f623f, blended, `cfu` | manifest `sources` and `fit` text | holds |
| research/discharge_publish.md:24 | earlier build 79ce4296, live 2026-12-27 to 2027-01-02, on HYDAT 2026-07-17 | earlier manifest; `git show e82156c1:` line 7; release-changes report head | holds |
| research/discharge_publish.md:26 | median 0.01 mm absolute; 3,223,412 watersheds; 14,808 (0.46 %); 1,390 (0.04 %); 17.7 mm; seven rivers to two decimals | wb_release_changes_20261019.txt, each line | holds |
| research/discharge_publish.md:27 | 27 of 4,532,843, 21 to the balance, 6 to routed, seven groups | same report's last section | holds |
| research/discharge_publish.md:28 | 303 parts are 24.4 GB; every balance part; ten routed parts, three monthly and seven daily | two manifests: 24.412 GB; 246 + 23 + 24 balance parts, all of them; routed 100, 200, 300 and BONP, COLR, KETL, OSPK, REVL, SMAR, UHAF | holds |
| research/discharge_publish.md:28 | 209 byte-identical; of 247 fit files only `fits.rds` changed | two manifests | holds |
| research/discharge_publish.md:28 | routed PCIC, tree and lookup the same by fingerprint and md5 | publish report:5-9 against the earlier segment reports' md5s and fingerprint | holds |
| research/discharge_publish.md:30 | the articles' bundles stand on the earlier build or one before it | all four bundles name 79ce4296 or its digest; #423 phase 7 covers them | holds |
| research/discharge_publish.md:32 | the earlier build brought `area_source` and the area rule | `git show e82156c1:` line 7; NEWS.md 0.16.0 | holds |
| research/discharge_publish.md:32 | no pick, depth, coverage, period or routed flow differs; 699,400 monthly and 19,637,000 daily rows scaled | segment_flow_compare_20260717.txt (53,800 x 13 and x 365) | holds |
| research/discharge_publish.md:32 | a0318b7's zone adjustment a per-zone indicator; pick moved at 10,656 | wb_refit_changes_20260717.txt:21 | holds |
| research/discharge_publish.md:34 | BUILD 4 h 47 min, two workers, 27,113,574,390 values, 0 differing, about 35 GB | build log; 33.43 + 1.46 GB | holds |
| research/discharge_publish.md:34 | the one before: 4 h 17 min on four; its daily table 172 min on four | planning/archive/2026-12-issue-379-flow-tables-area-rule/README.md:14 | holds |
| research/discharge_publish.md:34 | 24.4 GB uploaded in 2 h | upload log created 06:51:22, ended 08:52:50 (UTC-7) | holds |
| research/discharge_publish.md:34 | daily table 9 h 42 min on two, a first run on four stopped | segment_daily_output_20261019.txt: 581.7 min; the first run's log, four workers | holds |
| research/discharge_publish.md:34 | 8 GB a worker, 85 GB free, a second copy at the merge, a quarter of the cost | scripts/segment_daily_output.R:39-42; #393's progress.md:50-57 | holds |
| research/discharge_publish.md:36 | PUBLISH skips live ETags, reads the report at HEAD, refuses a change under `R/` or `scripts/` | scripts/discharge_publish.R:86-101, 119 | holds |
| research/discharge_publish.md:121 and its table | the live build's checks are the 20261019 report's | all 13 rows against publish report:42-69: counts, 0 differing, 9.09e-13, 2.98e-8, 3.64e-12, 2.33e-10 | holds |
| research/discharge_publish.md:168 | measured on the build then live, 79ce4296 | the script's report names the earlier digest | holds |
| research/discharge_publish.md:199 | 3,219,910 routed, 1,312,933 balance, 4,532,843; before 3,219,925 and 1,312,918 | publish report, "What a reader sees"; moves of 21 and 6 give the difference of 15 | holds |
| research/discharge_publish.md:209 | network join verified on the build then live | discharge_network_join_20260717.txt | holds |
| research/discharge_publish.md:219 | blended build live 2026-12-15 to 2026-12-27; the next live to 2027-01-02, moved none; the live one moved 27 | the two manifests, segment_flow_compare and wb_release_changes reports | holds |
| research/discharge_publish.md:219 | 20,186 of 20,497 changed, 276 at 0 in both, 35 the same | sums to 20,497; unchanged text | holds |
| research/discharge_publish.md:234 | `receipt.json` 153,468 bytes and the md5 the manifest names | fetched unsigned: 153,468 bytes, 6d50348e…, equal to the manifest | holds |
| research/README.md:22 | live build on HYDAT 2026-10-19, uploaded 2027-01-02 | as line 7 | holds |
| research/monthly_error.md:3 | built from July's fit as 79ce4296, live until 2027-01-02 | as line 24 | holds |
| archive README:5 | uploaded 2027-01-02; flow hardly moves | as above | holds |
| archive README:9 | section named "What is published now" exists; the old heading is cited nowhere outside the archive | grep | holds |
| archive README:24 | 2 h 1 min; 303 parts, `fits.rds`, receipt, manifest; no stale key; 760 match | upload log: 303 uploaded, 2 of 248 fit and receipt files, 0 deleted; my HEAD pass | holds |
| archive README:26 | ended at round 7 on the enumeration of 162 reports | progress.md, round 7 entry; review-round7 commit fddc62fe | holds |
| progress.md:69 | 13:51 to 15:52 UTC from e82156c1, 760 of 760 | log creation and last line; e82156c1 is the commit before 9981ee50 | holds |
| task_plan.md:140 | the upload ticked: committed report, code the build's, every file checked | upload log; report committed in 9981ee50 | holds |
| research/discharge_publish.md:30 | the reports that read the published tables stand there "until #423 reruns them" | #423 phase 5 and the reports naming an earlier build: finding 4 | does not hold |
| research/discharge_publish.md:112 (not changed) | "The live one has `recipe_id` 354453c1…", hashed in 172 s | live receipt: 84804592…, 202 s: finding 1 | does not hold |
| research/discharge_publish.md:160-161, 166 (not changed) | balance the pick on 20,497; routed on 33,314; 603 would change | segment_output_20261019.txt: 20,496 and 33,315: finding 3 | does not hold |
| research/discharge_publish.md:205 (not changed) | a load "from the live build" took 102 s (2026-11-15) | three builds have been live since: finding 5 | does not hold |
| research/README.md:19 (not changed) | SALR and BULK equal "the live one (#374)" | #374's build is 79ce4296: finding 2 | does not hold |
| research/pcic_scenarios.md:3 (not changed) | coverage report on "the live published build 79ce4296" | not live since 2027-01-02: finding 2 | does not hold |
| archive README:42-45 | what is owed, as now written | finding 6 | does not hold |

50 claims, 43 hold, 7 do not.

## Findings

- **[severity: bug]** research/discharge_publish.md:112 — "The live one has `recipe_id` `354453c191dc…`; crate hashed the 759 files it lists in 172 s." That is the replaced build's receipt. The live `receipt.json`, the live manifest's `receipt` entry and `data/checks/discharge_publish_20261019.txt` all give `84804592002d385b0dc04218949026970afbeaa40aaffec8b6df446ff4d2eb41`, hashed in 202 s (759 files still). A reader who checks `discharge.wet_load` against this line would take a table loaded from the live build for another build. Line 234, changed here, describes the new receipt, so the two disagree.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: bug]** research/README.md:19, research/pcic_scenarios.md:3 — Two index and provenance lines still call 79ce4296 the live build. The segment_group row says SALR and BULK equal the published product "on the blended build (#291) and the live one (#374)"; #374's build is 79ce4296, and neither group has been rebuilt against the live one (the reports `segment_group_{BULK,SALR}_20260717.txt` are July's). `pcic_scenarios.md` says the coverage report reads "the live published build 79ce4296". The twin of this phrase in `research/monthly_error.md:3` was mended in this commit ("live until 2027-01-02"); these were not.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** research/discharge_publish.md:160, 161, 166 — Under "Flow on segments measured further down their river" the present tense gives the replaced build's counts: the balance "is the `pick` on 20,497", "33,314 publish routed PCIC". In the live build they are 20,496 and 33,315 (`data/checks/segment_output_20261019.txt`, its section on segments coded further down the river; a count over the built parts also gives 20,496). "Another default on 603 segments, 600 to routed PCIC and 3 to the balance" reads 602, 599 and 3, by my count over the built parts' annual rows. One of the 27 moved defaults is in this set. The sections at 168 and 209 were marked "then live" in this commit; these lines carry only the date the rule was built in. Either the new counts, or the build they are of.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** research/discharge_publish.md:30 — "the reports that read the published tables, still stand on that build or an earlier one until #423 reruns them" promises more than #423 holds. Its phase 5 is "rerun or each named as the record of the build it read", it keeps the channel-scale report July's, and it does not name `temp_trait_candidates.txt`, `temp_baseline_own_line.txt`, `station_snap_compare_20260717.txt` or `segment_flow_compare_20260717.txt`, each of which names an earlier build's digest or commit. Those will stand on earlier builds after #423 too.
  - **Rule:** none
- **[severity: fragile]** research/discharge_publish.md:205 — "A load of the annual picks … from the live build into a scratch database took 102 s … (2026-11-15)". The build live that day was a0318b7; a1f0a66c, 79ce4296 and e482b727 have replaced it in turn. The commit changed the same phrase to "then live" at 168 and 209 and missed this one.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/archive/2027-01-issue-393-water-balance-refit/README.md:42-45 (and task_plan.md:141-143) — The owed list still speaks from before the upload. The step that guards against losing a run says to move "the run and stations file the published tables were built from" under `data/wb/_pre393/`. Since the upload the published tables are built from `47d09f623f`; what belongs there is `042b51cc4a` with July's published fit and stations file, as `CLAUDE.md` says. Read as written, the shipped run goes to the set-aside folder, or both halves of the sentence name one run. In the same list "Once the upload has run" has happened, and "the set-aside copy of the published tree" is now the replaced tree. Name the run.
  - **Rule:** code-check.md "Documentation Staleness"

No private matter was found in the changed lines.

## Limits

- The 760 live files were checked by size and ETag (single uploads, so the ETag is the md5), not downloaded. Only the manifest and the receipt were read whole; the live manifest is byte-identical to the built tree's.
- Values inside the parts were not compared again: the table of checks rests on the tracked report. My counts in finding 3 read the built tree's annual rows; the earlier build's 603 could not be reproduced the same way, as its parts were not read.
- The owner's answer to the upload question is recorded in #393's body with the day, not the hour; the hour in progress.md agrees with the log's creation.
- The costs quoted for a kept piece (a quarter) and for a worker (8 GB) were held to the progress notes and the script's comment, not measured.
- Articles, their bundles and reports on an earlier build were left alone where the text says they wait on #423.
- Outside the range: the bodies of #423 and pull request #426 still say the build is not uploaded (#393's records the upload), and `research/discharge_publish.md:176` leaves the depth question to the owner under #392, which is closed, as is #388. Neither is counted above.
