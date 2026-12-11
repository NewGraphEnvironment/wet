# Code check, round 3: branch 305-backlog-sweep-2026-12-07 against origin/main 54911015

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen; `|` rows and evidence skipped), with "The probe is broken before the world is" ("Fetch the authoritative copy", "Write the numbers last"), "Written data outlives the fix" (every artifact quoting a changed value, issue bodies included), "A guard's scope, escape hatches, and remedies" (terminate by enumerating claims) and "A fix lands in one of two callers that share a harness" (a merge of the default branch) the ones this diff's shape matches. Not read: the H3s under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`; none of their index lines names a tool or shape this diff uses.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read. The diff changes only Markdown under `planning/`, and no index line names a tool, shape or pattern it uses.

## Mechanism

**State written as a snapshot, held in many copies, and corrected copy by copy.** Each fact about the world outside the file (a PR's state, whether a move is in flight, what a branch edits, how many issues are open) was written once at the park (2026-12-07), again at the go, and again in review, into several places at once: the Moves rows (`state`, `waits on`), the `**Verified:**` paragraph, batch prose and Touches lines, Singles, `## Closed and transferred`, three filed issue bodies, `task_plan.md`'s report and correction lines, `progress.md`, and `findings.md`'s draft. Two PRs merged during the build window and one during review, and each correction was applied to the copies the corrector was looking at. Round 2 found the copies the go's correction missed (row 39, the closed list, #283, #308's body). A second form of the same mechanism: an edit that removes or moves a block leaves a sentence elsewhere pointing at it (round 2's `### Resume` pointer).

**Where it reaches:** every row, paragraph and body listed above, plus every internal pointer from one plan file to a heading in another (`## Draft of the pass`, `## Research issue body`, `## Frozen set`, `### Answered at the plan gate`, "Decided at the gate", `## Closed and transferred`) and every progress line that points at a commit.

The table below enumerates every sentence the branch wrote or changed in `planning/backlog.md`, the three issue bodies, `task_plan.md` and `progress.md`. It does not filter by word. For `findings.md` it records only whether each dated or draft block carries its framing. Review files are records of their rounds.

## Claims

Sources: `gh pr view` / `gh issue view` on 2026-12-11 23:22 UTC; `git log`, `git diff origin/main HEAD`; a clash script over the branch file's Moves rows and `**Touches:**` lines (my own; not the private parser).

| location | claim | checked against | verdict |
|---|---|---|---|
| backlog.md Verified ¶ | verified 2026-12-07 against 52 open issues | `findings.md` `## Frozen set`: 52 entries | holds |
| backlog.md Verified ¶ | re-listed at the go 2026-12-11 against 48 | 52 less #279, #282, #292, #293, all closed before e46b5fa2 (13:36Z to 13:38Z; #282/#293 2026-12-07) | holds |
| backlog.md Verified ¶ | #301 split from move 36; #302 filed by move 39 | issue bodies, PR #306 body ("Relates to #302 (filed here...)") | holds |
| backlog.md Verified ¶ | premises read against the tree at 9018a94 | 9018a94 is an ancestor of HEAD; park commit 9e399f30 sits on it | holds |
| backlog.md Verified ¶ | PR #303 rewords the eight archive READMEs and adds a `CLAUDE.md` line | `gh pr view 303 --json files`: 8 READMEs besides its own archive's, plus `CLAUDE.md` (`### An archive README names a check by what it does`, line 164) | holds |
| backlog.md Verified ¶ | owner's answers at move 36's gate on 2026-12-07 | PR #303 merged 2026-12-07T15:00Z | holds |
| backlog.md Verified ¶ | move 39's code sources `scripts/segment_traits_lib.R` from `scripts/air_publish.R` and adds it to `air_code_files` | `scripts/air_publish.R:44`, `scripts/air_publish_lib.R:33` on HEAD | holds |
| backlog.md Verified ¶ | so the edit #302 asks for stales both trees' code lists | same lines; `research/catchment_traits_segments.md:28` says so | holds |
| backlog.md Verified ¶ | moves 35 and 36 merged between the report and the go (PRs #304, #303) | park 2026-12-07T08:37Z; #303 merged 15:00Z that day, #304 2026-12-11T13:36Z; go merge 0e83e551 at 23:11Z | holds |
| backlog.md Verified ¶ | those merges closed #279, #282, #292, #293 | closedAt of each; #279 by hand 2 min after #304 (accepted wording) | holds |
| backlog.md Verified ¶ | batch 41 gained the files PR #306 edits; moves not yet started that edit them wait on move 39 | PR #306 file list; rows 33, 34, 37, 38, 40, 41, 42 all list 39 | holds |
| backlog.md Verified ¶ | PR #306 merged during this pass's review, closing #296 | merged 23:16:41Z, after e46b5fa2 (23:14:05Z); #296 closed 23:16:42Z | holds |
| backlog.md Verified ¶ | #283 left open until the air tree's upload (a single) | #283 OPEN; PR #306 body: "stays open until the air tree's upload ... marked done by hand"; Singles lists it | holds |
| backlog.md Verified ¶ | move 33 is in flight (PR #290) | PR #290 OPEN | holds |
| backlog.md Verified ¶ | research check flags eight files; `station_water_temperature.md` by words and age, header 2026-10-06, only logger and duckdb sections re-verified | file header line 3; round 1 ran the check (3,017 words) | holds |
| backlog.md Verified ¶ | #113 and #215 name the file for the duckdb note and logger rows only | each body greps the filename (2 and 1 hits) | holds |
| backlog.md Verified ¶ | consolidate and re-verify issue filed as #309 | #309 OPEN, title matches | holds |
| backlog.md Verified ¶ | nothing outside this repository on the trees' points or the archive wording | round 1's organisation search; not re-run here | holds (as recorded) |
| backlog.md row 33 | waits on 32, 34, 35, 36, 37, 38, 39, 40 (39 added) | clash script: 33/39 share `CLAUDE.md`, `research/catchment_traits_segments.md` | holds |
| backlog.md row 34 | waits on 28, 36, 39 (39 added) | clash 34/39 on `CLAUDE.md` | holds |
| backlog.md rows 37, 38, 40 | 39 added to each, main's other waits kept | `git diff origin/main HEAD`: only the added `, 39` differs | holds |
| backlog.md row 39 | main's ticked row, unchanged | not in the diff against origin/main | holds |
| backlog.md row 41 | #307, batch 47, open, lane P, waits 33, 34, 36, 37, 38, 39, 40, sonnet | clash script: every clash of 41 with an open move ordered directly; 36 and 39 done (accepted) | holds |
| backlog.md row 42 | #308, batch 48, waiting on the two uploads, lane Q, waits 33, 34, 37, 38, 39, 40, 41 | clash script: every clash of 42 ordered directly; #308 body lists the same seven | holds |
| backlog.md lanes (all open moves) | every clash among open moves ordered by a wait | clash script: all direct except 34/38 (through 37, accepted); no unordered pair | holds |
| backlog.md Order row 47 | #307; member #301; gate and why | issue #301 "To decide first" line; #307 body | holds |
| backlog.md Order row 48 | #308; member #302; gate and why | #302 title; seven cells like row 46 | holds |
| backlog.md batch 41 Touches | the last seven added from PR #306 | PR #306 files: compare script, lib, test, `CLAUDE.md`, `research/catchment_traits_segments.md`, `planning/archive/2026-12-issue-296-air-point-datum/`, `data/checks/air_point_compare_2025.txt` = 7 (`NEWS.md` left out by convention) | holds |
| backlog.md batch 47 carry line | `- [ ] Carried by move 41, #307` is the section's first checkbox | file line 980 | holds |
| backlog.md batch 47 prose | counts 115/61 and 141/85, 2026-12-06, classes not counted | #301 body lines 5, 6 | holds |
| backlog.md batch 47 prose | `planning/backlog.md` and a hand-written line of `CLAUDE.md` name that repository | hand-written `CLAUDE.md` line 146 names it; backlog "How to use" names its parser | holds |
| backlog.md batch 47 prose | follows move 36, merged | PR #303 MERGED | holds |
| backlog.md batch 47 prose | a no at its gate closes #301 and ticks the move with its address | a rule this repo sets, not a fact | holds |
| backlog.md batch 47 Touches | archive, backlog, `CLAUDE.md` | parser reads three backticked paths | holds |
| backlog.md batch 48 carry line | `- [ ] Carried by move 42, #308` | file line 999 | holds |
| backlog.md batch 48 prose | the comparison is through `wet_catalog()` of `point_x`/`point_y`; waits on 39 for the rebuilt tree and on two uploads | #302 title and body; row 42 state | holds |
| backlog.md batch 48 prose | since move 39 the lib is in both code lists | `scripts/air_publish_lib.R:33` | holds |
| backlog.md batch 48 gate | sentence left to `CLAUDE.md` and the research files, "where move 39's pull request put it" | `CLAUDE.md:56` ("the air build reads the same constant, #296"), `research/air_temperature_segments.md:18`, `research/catchment_traits_segments.md:28` | holds |
| backlog.md batch 48 Touches | lib, `CLAUDE.md`, both research files, compare lib and test, a new script and its report | paths exist on HEAD except the new script (named "a new") | holds |
| backlog.md Singles #283 | built by move 39 (PR #306), open until the rebuilt air tree's upload once anonymous reads open; move 42 waits on it | PR #306 body (`air_temperature/*` bucket policy, then upload); row 42 state | holds |
| backlog.md Closed #292 | closed by move 35's PR #304, batch 42 | PR #304 closes #292 | holds |
| backlog.md Closed #279 | closed by PR #304 (batch 42) | closed by hand after #304, accepted | holds |
| backlog.md Closed #296 | closed during this pass's review by PR #306, batch 41 | PR #306 closes #296, merged during round 2 | holds |
| backlog.md Closed #293, #282 | closed by PR #303 (batch 43); the rest is #301, batch 47 | PR #303 closes both | holds |
| coverage (whole file) | every open issue placed | 50 open = 47 of the frozen 52 + #307, #308, #309; each number appears in the file | holds |
| merge resolution | nothing of main dropped | `git diff origin/main HEAD --stat`: only `planning/`; the six `-` lines in backlog.md are rows 33, 34, 37, 38, 40 and batch 41's Touches, each re-added with only this pass's edit | holds |
| #307 body | waits on 33, 34, 37, 38, 39, 40, which edit `CLAUDE.md`; 33 and 39 also `planning/archive/`; follows move 36, merged | row 41 (36 named separately); PR #290 and #306 file lists add archives | holds |
| #307 body | eight READMEs move 36 reworded; counts; `CLAUDE.md` hand-written line | as batch 47 above | holds |
| #308 body | only `CLAUDE.md` and research files say the lib is shared since PR #306 | the three lines above; `scripts/segment_traits_lib.R` has no such comment | holds |
| #308 body | waits on the two uploads and on 33, 34, 37, 38, 39, 40, 41; with 39 also the lib, the compare lib, both research files; with 33 `research/catchment_traits_segments.md` | row 42; batch 41 Touches (the lib is named there, though PR #306 did not edit it); PR #290 files | holds |
| #308 body | air build sources the lib for `trait_point_pipeline`; lib in `trait_code_files` and `air_code_files` | `scripts/air_publish.R:44`, `scripts/air_publish_lib.R:33` | holds |
| #309 body | 3,017 words; header 2026-10-06; three sections re-verified at the dates given | file header; round 1's check output | holds |
| #309 body | sections "The archive", "Junk readings and the `valid` range", "Days", "Baseline", "Not yet done" exist | headings at lines 5, 15, 19, 26, 103 | holds |
| #309 body | the six files named exist; #219 is PCIC's water temperature | `ls`; #219 title | holds |
| #305 body | answers 1 (place as move 41) and 2 (file it) under `### Answered at the plan gate, 2026-12-11` | `gh issue view 305` | holds |
| task_plan.md:7 | 2 moves, 2 batches, 0 closures, 52/52 placed | Moves rows 41, 42; no proposed closure | holds |
| task_plan.md:11 | the Plan review ran the same day (`review-plan.md`) | file exists, dated 2026-12-07 | holds |
| task_plan.md:12 | lanes P and Q shared with 36 and 39, each waiting on that move | rows 41 (P, waits 36) and 42 (Q, waits 39) | holds |
| task_plan.md:13 | waits on 35 and 39; the in-flight pairs unordered | superseded at the resume (no row waits on 35), line 17 says so | holds as record |
| task_plan.md:14 | draft holds 49 lines | 49 non-blank lines inside the draft's fences (58 with blanks) | holds |
| task_plan.md:16 | owner's answers 1 and 2 | #305 body | holds |
| task_plan.md:17 | moves 35, 36 merged after the park, closing four; move 39 opened PR #306; batch 42 Touches unchanged; no row waits on 35; 42 drops 36; 41 keeps it | PR merge times; `git diff origin/main HEAD` (batch 42 Touches not in it); rows 41, 42 | holds |
| task_plan.md:18 | PR #306 merged during round 2; main merged in; #296 listed; #283 a single; Verified ¶ and #308 updated | 70f20f42; backlog lines 1038, 1048; #308 body | holds |
| task_plan.md `### Proposed closures` | none | Closed list holds only issues closed by merges | holds |
| task_plan.md `### The moves and their batches` | waits lists include 35 (41) and 33 to 41 (42); "where move 39's last phase puts it" | superseded by lines 17 and 18 | holds as record |
| task_plan.md:38 Ranked 1 | Move 36 (PR #303, open) is first | true at the park (08:37Z, before the 15:00Z merge); PR #303 now merged, framed by line 17 | holds as record (stale, framed) |
| task_plan.md:39 Ranked 2 | uploads; "the air tree once move 39 rebuilds it" | move 39 has rebuilt it (PR #306); framed by line 18 | holds as record (stale, framed) |
| task_plan.md:40 Ranked 3 | move 26 open with nothing in its way, clashing with no open move | row 26 waits on 17 (ticked); clash script: no clash for 26 | holds |
| task_plan.md:44 lanes | 41 waits 33 to 40, 42 33 to 41, 34/37/38/40 gain 35 | superseded by line 17 | holds as record |
| task_plan.md:52 placed count | 12 umbrellas + 20 members + 19 singles + #305 = 52 | 12 open moves at 9018a94; Singles at 9018a94 hold 19 open issues | holds |
| task_plan.md:59 pointer | the issue body's `### Answered at the plan gate` | heading exists in #305 (with ", 2026-12-11") | holds |
| task_plan.md pointers | `findings.md`'s `## Frozen set`, `## Draft of the pass`, `## Research issue body` | headings at findings.md 24, 79, 214 | holds |
| task_plan.md Phase 3 | the archive README rule "as move 36's `CLAUDE.md` rule asks once merged" | rule merged (`CLAUDE.md:164`); "once merged" is now spent, harmless | holds |
| progress.md:5-8 | parked 2026-12-07, resumed 2026-12-11 | 9e399f30, 0e83e551 | holds |
| progress.md:10-12 | the resume merged origin/main, listed plan files, read answers | 0e83e551; task_plan.md:16 | holds |
| progress.md:16 | moves 35, 36 merged meanwhile; 48 open of 52; four GO-CLOSED; no GO-NEW/GO-MERGED; corrections; coverage 52 placed; lanes; scans; filed #307, #308, #309 | as the rows above, at e46b5fa2 | holds |
| progress.md:17 | "Commits: the backlog pass commit below" | nothing follows that line but `Next:`; the commit it means is e46b5fa2 | **wrong** (dangling pointer) |
| findings.md `## What the read found (2026-12-07, at 9018a94)` | moves in flight 33, 35, 36, 39 (branch, no PR), etc. | dated heading | holds as record (framed) |
| findings.md `## Draft of the pass` and umbrella drafts | draft waits lists, "move 39's last phase puts it", "has not rebuilt the air tree yet" | framed as draft; task_plan.md:17-18 name what superseded them | holds as record (framed) |
| findings.md `## Research issue body` | equals #309's body | diff of the fenced draft against `gh issue view 309`: one trailing blank line apart | holds |
| public text (all added lines, three bodies) | no host or machine name, home or absolute path, private repo or internal script name | grep over the added lines and bodies | holds |

## Findings

- **[severity: fragile]** planning/active/progress.md:17 — "Commits: the backlog pass commit below" points at nothing. The line was written when that commit was the one being made. Now the only thing after it is `- Next:`, and the file names no commit SHA. When the file is archived, a reader cannot tell which commit carried Phases 1 and 2. That is e46b5fa2, the "Backlog pass" commit; the review's merge, 70f20f42, carried the review corrections. This is the same class as round 2's (b), a sentence pointing at something an edit moved. Name the SHA, e.g. "Commits: e46b5fa2 (the pass); 70f20f42 (main merged in, the review's corrections)".
  - **Rule:** code-check.md "One fact derived twice" (a pointer kept by hand is a derived fact: cite the commit)

No other finding. Every state claim, count, `waits on` cell and internal pointer the branch wrote holds against `gh` and git as of 2026-12-11 23:22 UTC. The stale lines in `task_plan.md`'s report and in `findings.md`'s drafts are each framed by a dated heading or by task_plan.md's "Corrected at the resume" or "Corrected in review" lines. The merge resolution drops nothing of main's.

index, diff and changed files read from file
