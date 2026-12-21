# Code-check round 3: #359 backlog sweep (branch diff da2d8d91...HEAD)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (all fourteen, table rows skipped), and two rules that stand alone: "Documentation Staleness" and "A pluralisation marker takes the quantity of whatever was substituted last". The other headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" not read (about 25): the diff is planning prose and Markdown tables only.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: no heading read. The diff adds no R, shell or spatial code, and no index line in them names a tool, shape or pattern it uses.
- index, diff and changed files read from file.

## Findings

- **[severity: fragile]** planning/backlog.md:760 — "its check reads as the GEOGLOWS line written as its neighbours" rewrites #355's acceptance check in the backlog only. #355's body (read 2026-12-20) still lists, as its second checkbox, "Rerun the script and commit the report; only that line and the code commit should move". The backlog's own sentence before it says correctly that the same rerun moves more than that (the "rules 4 and 5" line at report line 12 and the two "not run" lines at 21 and 22, from `r4_ran` and `r5_ran` in `scripts/pcic_coverage.R` lines 138 and 139). Read as a statement of what #355's check says, the clause is false against #355. Read as a rescope, it is written where move 25's build and its merge will not look. Move 25's pull request closes #355, and whoever ticks #355 at the merge reads its body, which its rerun cannot satisfy. The sweep's plan edits #241's and #113's bodies but not #355's. Fix: give #355's body the same rescope, for example by rewording its second checkbox to "the GEOGLOWS line is written as its neighbours; the same rerun also reports rules 4 and 5 as run", by the same `updatedAt`-guarded edit the plan uses for #241 and #113, and record the edit in the plan. Alternatively, drop the clause from the backlog and leave #355's check to move 25.
  - **Rule:** code-check.md, "Written data outlives the fix" (when a derived value changes, list every artifact that quotes it, issue bodies included)

### Note, not a finding of this diff (move 25's plan)

The Touches line now lists `research/pcic_channel_scale.md` because move 25's Phase 4 is to "reword what is now false across `research/`". That step's grep patterns are "wait on PCIC", "asked first", "not run" and "move 25", and none of them matches the file's three stale lines (18, 92 and 94 on move 25's branch, which say "waits on PCIC" and "ask first"): the grep returns rc 1. As a Touches entry it is a harmless forecast, since a lane needs only a superset. But move 25 will not reword those lines unless someone tells it to. This could go into the #241 comment the plan already writes.

## Enumeration

**Mechanism.** Both earlier findings came from compression. A cell or a sentence summarising a source was edited for the new member or the new scope, and was then checked against the edit alone rather than run again against each source. A count-dependent word ("both") outlived a change in membership, and a qualifier from the source ("no request", to PCIC) was dropped when it was restated as a general claim (code-check.md, "A guard's scope, escape hatches, and remedies": "Compression runs both ways"). This round's finding is the same mechanism with the source's own wording moving the other way. #355's check was restated in a new form, and the source, #355's body, was left saying the old one.

**Candidate set, by construction.** It has two parts. The first is every `+` line of `git diff da2d8d91...HEAD -- planning/backlog.md`, split into clauses: the Verified paragraph (34), the Moves row (1), the Order row's changed cells (4), the Touches line (12 paths and 2 qualifiers), the fold paragraph (10) and the #113 Singles line (7). The second is every other copy in `planning/backlog.md` of a fact the diff changed (10). **Size: 80.**

### Verified line (lines 217-230)

| # | clause | verdict | source |
|---|---|---|---|
| 1 | verified 2026-12-20 against 42 open issues | true | rounds 1-2; the plan's placed count (16 + 5 + 20 + #359 = 42) |
| 2 | a read of every open issue the file did not place (#355) and its comments | true | #355 is the only unplaced issue besides the exempt #359; #355 has no comments |
| 3 | #355 filed on 2026-12-19 by move 40's plan | true | `createdAt` 2026-12-19T10:35:56Z; body: "Found while planning backlog move 40 (#299)" |
| 4 | premise read against `origin/main` at da2d8d91 | true | `git rev-parse origin/main` after a fetch: da2d8d91 |
| 5 | script and report still print "GEOGLOWS v2: no report scores it yet" | true | `scripts/pcic_coverage.R` line 258; report line 33 |
| 6 | move 25's branch already replaces the line in the script | true | commit 3c4bdbb4 on the branch; its diff is exactly that line, in its neighbours' form |
| 7 | and plans the report's rerun | true | move 25's task_plan, Phase 4, line 86 |
| 8 | the owner's answer at its plan gate (2026-12-19) that its PR closes #355 too | true | move 25's Decisions, 3; #241 body, "Answered at the plan gate, 2026-12-19" |
| 9 | so #355 joins batch 27 | true | backlog lines 275, 331 and 761; #241's members table has the #355 row |
| 10 | the batch's Touches gain the files that branch edits | true | the six non-planning files the branch edits are all on the line. The line also gains planned and forecast files, which the clause does not exclude |
| 11 | its own PR (PR #354) merged since the last pass's report | true | merged 2026-12-19T08:20Z |
| 12 | move 38 (PR #349) merged | true | merged 2026-12-19T08:46Z |
| 13 | move 40 (PR #356) merged | true | merged 2026-12-19T11:28Z |
| 14 | move 41 (PR #357) merged | true | merged 2026-12-19T20:00Z |
| 15 | move 42 (PR #358) merged | true | merged 2026-12-19T22:20Z |
| 16 | PR #337 (#325) is still open | true | `gh pr list`: OPEN |
| 17 | so moves 44 and 45 still wait on it | true | rows 44 and 45: "**waiting** on PR #337" |
| 18 | moves 25 and 46 are claimed | true | both branches are on origin |
| 19 | move 25 building on its branch | true | tip 9be20719; Phase 3's resume and Phase 4 are open |
| 20 | move 46 parked | true | origin tip 13517dfc "Initialize PWF baseline for #353 (parked)" |
| 21 | research check: seven files flagged, by words alone | true | `research_check.sh` on this tree: 7 FLAG lines, each "words" only |
| 22 | the six an earlier pass settled | true | the 2026-12-19 pass's seven, less `runoff_prior_art.md` (rounds 1-2) |
| 23 | `station_water_temperature.md` at 3,045 words | true | `words=3045` |
| 24 | after move 38's logger edits | true | 7908565c and ed2df418 (2026-12-17, #295) |
| 25 | re-read by move 43 on 2026-12-14 | true | header Verified 2026-12-14, #313; PR #318 |
| 26 | settled by the same method, so no issue | true (judgement) | the plan's decided bullet |
| 27 | `runoff_prior_art.md` no longer flagged after move 40 | true | at 4d4a5161: FLAG age (verified 2026-09-26); now OK, verified 2026-12-19 by #299's commits |
| 28 | across the organisation, nothing outside this repository bears on #355 | true | org search for "GEOGLOWS": wet#355, wet#241, and three issues in another repository on decoding and extraction, none about the report line |
| 29 | the fwapg fork's open question on routing PCIC's flow on the FWA bears on scenarios, not on the line | true | fwapg#28, "run Raven routing on the FWA instead of crosswalking PCIC outlets?" |
| 30 | #113's upstream report closed as fixed on 2026-11-19 | true | `duckdb/duckdb-r` issue 2883: CLOSED 2026-11-19T06:53Z, COMPLETED |
| 31 | the fix shipping in duckdb-r 2.0.1 (released 2026-11-25) | true | release v2.0.1 published 2026-11-25T05:48Z; the fix is in it per rounds 1-2 |
| 32 | so no reply is owed | true | #113's step 4 asked for a retest reply to the maintainer's request on the RC; the report is closed |
| 33 | its retest and the research note's update remain | true | #113 body, "Where it stands (2026-12-20)" |
| 34 | #359 | true | this sweep |

### Moves row and Order row

| # | clause | verdict | source |
|---|---|---|---|
| 35 | Moves row 25: "(3 issues)" | true | #4, #205, #355 |
| 36 | Order row 27: members "#4, #205, #355" | true | #241's batch 27 table |
| 37 | Order row 27: count 3 | true | three members |
| 38 | why here: "#4 and #205 both read paths PCIC's robots.txt disallows" | true | rule 4 reads `/hydromosaic` and rule 5 reads `/data/`; #205's grid and calendar claims are read from `/data/` (move 25's Phase 2). `scripts/pcic_coverage.R` sends no request, so #355 is rightly left out |
| 39 | "so one logged session serves both" | true | accepted in rounds 1-2; row cells intact (8 `\|` each on rows 275 and 331) |

### Touches line (line 749)

| # | entry | verdict | source |
|---|---|---|---|
| 40 | `scripts/scenario_basis.R` | true | edited on the branch |
| 41 | `data/checks/scenario_basis_20260717.txt` | true | Phase 4 commits it |
| 42 | `research/pcic_scenarios.md` | true | Phase 4 |
| 43 | `research/pcic_hydrology.md` | true | edited on the branch |
| 44 | `scripts/scenario_basis_lib.R` | true | edited on the branch; exists on main |
| 45 | a new `tests/testthat/test-scenario_basis_lib.R` | true | absent on main, added on the branch |
| 46 | `scripts/pcic_coverage.R` | true | edited on the branch (3c4bdbb4) |
| 47 | `data/checks/pcic_coverage_20260717.txt` | true | Phase 4 rerun |
| 48 | `research/pcic_channel_scale.md` | true as a forecast | stale lines 18, 92 and 94; move 25's grep misses them (note above) |
| 49 | `research/README.md` | true | Phase 4 |
| 50 | `CLAUDE.md` | true | edited on the branch |
| 51 | `research/pcic_coverage.png` | true | exists; written by `scripts/pcic_coverage_map.R` |
| 52 | qualifier: png "only if the coverage group table's md5 moves" | true | Phase 4, line 86; the rehearsal found the md5 unmoved (progress line 187) |
| 53 | qualifier: every path backticked and real | true | `git cat-file -e` on main or the branch for all 12 |

### Fold paragraph (lines 757-761)

| # | clause | verdict | source |
|---|---|---|---|
| 54 | the 2026-12-20 pass folds in #355 | true | this diff |
| 55 | the coverage report still says no report scores GEOGLOWS v2 | true | report line 33 on main |
| 56 | which move 40 made false | true | PR #356 "Score GEOGLOWS v2 at the calibration gauges" |
| 57 | move 25 reruns that report after rules 4 and 5 | true (as planned) | Phase 4: the scenario report first, then the coverage rerun |
| 58 | has already replaced the line on its branch | true | 3c4bdbb4 |
| 59 | the owner decided at its plan gate (2026-12-19) that its PR closes #355 | true | decision 3 |
| 60 | the same rerun reports rules 4 and 5 as run | true (as forecast) | `r4_ran` and `r5_ran`; rule 5's preview ran (progress line 148), and rule 4 waits on the listings the plan completes first |
| 61 | more than #355's one line moves in that report | true | report lines 12, 21 and 22 depend on the scenario report |
| 62 | its check reads as the GEOGLOWS line written as its neighbours | **wider than source** | #355's body still says "only that line and the code commit should move" (finding) |
| 63 | "Members add #355." | true | on one line, read by `backlog_moves.sh`'s `members()` (`Members( add\|:)[^.]*`) |

### #113 Singles line (lines 1361-1363)

| # | clause | verdict | source |
|---|---|---|---|
| 64 | the duckdb icu autoload | true | #113's title and body |
| 65 | the upstream report closed as fixed on 2026-11-19 | true | as row 30 |
| 66 | the fix shipping in duckdb-r 2.0.1 | true | as row 31 |
| 67 | so no reply is owed | true | as row 32 |
| 68 | left: a retest on 2.0.1 | true | #113 body |
| 69 | the research note updated with it | true | #113 body: `research/station_water_temperature.md` |
| 70 | whether the `epoch_ms()` workaround and the `LOAD icu` advice can go | true | #113 body |

### Other copies in planning/backlog.md of a fact the diff changed

| # | copy | verdict | source |
|---|---|---|---|
| 71 | batch 27's members: section lead (line 744) names #4 and #205 with no count word, and the fold paragraph adds #355 | true | lines 744-747 and 757-761 |
| 72 | batch 27 in the umbrella: #241's members table | true | rows for #4, #205 and #355 |
| 73 | what reads PCIC: line 746, "Waits on move 24, so one session reads from PCIC at a time" | true | unchanged; move 24 done |
| 74 | what reads PCIC: line 40, "#4 and #205, left open in batch 10" | true | dated history |
| 75 | #113: lines 126 and 1150 (the duckdb note is #113's) | true | still #113's |
| 76 | PR #337 open: rows 294-295, line 356, lines 1212-1217, 1262-1263 and 1379 | true | OPEN. Line 1262 reads "As PR #337 did", which is pre-existing and not in this diff |
| 77 | PR #337 in the dated pass lines 172, 190-192 and 210-211 | true | dated records |
| 78 | move 25's state: row 275 "open", line 742 "- [ ] Carried by move 25" | true | not merged |
| 79 | move 46's state: row 300 "open", line 1321 | true | parked, not merged |
| 80 | move 46: line 1342, "move 45 waits on it" | true | row 45 waits on 46 |

80 items: 79 true (two of them as forecasts), 1 wider than its source (row 62).
