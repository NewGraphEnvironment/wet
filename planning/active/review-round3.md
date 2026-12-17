# Code-check round 3 (#346): present-state statements and counts

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms`, table rows skipped. Read with most weight: "A guard's scope, escape hatches, and remedies" (the six ways a restatement names its population; enumerate every claim the diff makes about other systems), "One fact derived twice" (a count beside the list it summarises), "Written data outlives the fix" (every copy of a changed fact), "The probe is broken before the world is" ("Fetch the authoritative copy of anything a claim rests on"). None of the `## Rules that stand alone` headings applies to a planning-text diff; not read beyond the index.
- `code-check-shell.md`: the index only; the one heading near this work, "A failed `git fetch` leaves the comparison you make next reading stale refs", applied by fetching before every comparison. The rest (about 100 headings) not read: the diff holds no shell.
- `code-check-r.md`, `code-check-spatial.md`: no heading's tool, shape or pattern is in this diff (no R, no spatial code); none read beyond the index.

## Mechanism

The two earlier rounds' defects share one cause: a sentence about the present state of something outside this file (another repo's issues and pull requests, a claim label, a count of conditional files) was written once, from one reading, and then carried unchanged into text dated at a later moment or into a second place that restates it, with nothing re-reading the source. Two variants reach this round. (a) A statement about another repository's code written from an account of that code (the issue bodies and the park's summary) rather than from the code itself: it can be wrong at the moment it was written, so re-dating it at the go does not help, and only reading the code settles it. (b) A fact the pass changed (which moves wait on PR #337) that the file also states by hand in a second place, the single for #325, which the pass did not touch.

## Enumeration

Measured 2026-12-17 07:28 UTC onward, after `git fetch`; origin/main at 20703008, already merged into HEAD 4d6c4ea2.

New `**Verified:**` paragraph (`planning/backlog.md` lines 182-200):

| # | statement or count | verdict now |
|---|---|---|
| 1 | 56 open issues at the report; re-listed at the go against 53 | true: 53 open issues now (non-PR), and 53 + #276, #294, #312 = 56 |
| 2 | #276, #294 and #312 closed since the report, by move 37's pull request | true: all three closed 2026-12-17 03:50:33-34 UTC, a second or two after PR #340 merged (03:50:32) |
| 3 | #339, #344, #345 filed since the last pass's report | true: created 2026-12-15 20:56, 2026-12-16 15:19 and 16:28 UTC; the preceding paragraph already says #339 came after that pass's report |
| 4 | premises at 33f396ea (#339 reader, #344 header, #345 lake) | true at 33f396ea; none of `R/wet_station_daily.R`, `R/wet_station_snap.R`, `research/discharge_publish.md` moved on main since; #345's read of `wet_snap_lake()` / `wet_snap_pick()` holds at HEAD (lines 68-117, 146) |
| 5 | move 34 merged (PR #338), PR #343 merged, move 37 merged after the report (PR #340) | true: merged 2026-12-16 14:01, 14:36 and 2026-12-17 03:50 UTC; report at 2026-12-16 18:26 UTC |
| 6 | #325's pull request (PR #337) is open | true |
| 7 | moves 24 and 38 are claimed | true: #240 and #295 are the only open move umbrellas labelled `in-flight` (#346 is this sweep); their branches are on origin |
| 8 | on #325's branch `R/wet_station_daily.R` is one of the files its inputs cache is keyed on | true: `tf_inputs_code`, `scripts/temp_flow_lib.R` line 181 on origin's branch at 18474e5d |
| 9 | "#325's three reports" | true: the three named in batch 52 exist on that branch |
| 10 | move 44 now waits on PR #337 too | true: `backlog_moves.sh prwaits` prints moves 44 and 45 on PR #337 |
| 11 | research check: the same seven files | true: `research_check.sh` flags seven (six by words, `runoff_prior_art.md` by age) |
| 12 | `runoff_prior_art.md` is #265's in batch 46 | true: #265 open; batch 46's text says #297 closes #265 |
| 13 | the water temperature archive's repository: one open issue on its discharge parameter (stored provisional values replaced after archiving), none on all-zero records or day stamps | true: four open issues, one on discharge (filed 2026-11-28); no PRs open |
| 14 | knowledge's low-flow work merged on 2026-12-17 after the report | true: its PR merged 03:42:40 UTC |
| 15 | it reads `wet_station_snap()`'s `lake`, setting it to `NA` where a snap is refused | true (knowledge `data-raw/window_low_flow.R` lines 126-133 on main) |
| 16 | it reads `wet_station_daily()`, "so batch 56's choice and #339's reach it" | **false for #339**: finding 1 |
| 17 | "either leaves its workaround harmless" | true for both |

Moves rows:

| # | statement or count | verdict now |
|---|---|---|
| 18 | row 42: batches 48, 57 "(3 issues)" | true: batch 48 holds #302, #249; batch 57 #344 |
| 19 | row 44: batches 51, 52, 53, 56 "(7 issues)" | true: 2 + 3 + 1 + 1; `members_check.sh --list` on #341's live body prints the same seven under the same batches |
| 20 | row 44 state `**waiting** on PR #337` | true; parses (`list` reads `waiting`) |
| 21 | row 44's and row 42's waits-on columns still list moves 34 and 37, now merged | by design: `free` reads ticks, and every row keeps merged moves in this column |
| 22 | every Moves and Order row has as many cells as its header | true: 47 Moves lines and 59 Order lines, all with 8 pipes |

Order rows 52, 53, 56, 57:

| # | statement or count | verdict now |
|---|---|---|
| 23 | row 52 count 3 (#317, #319, #339) | true |
| 24 | row 52: the cache keyed on `R/wet_station_daily.R` | true (item 8) |
| 25 | row 53: donor cache rebuilt after batches 52 and 56 | consistent with sections 53, 56 and #341's body |
| 26 | rows 56 and 57 count 1 | true |

Section 52:

| # | statement or count | verdict now |
|---|---|---|
| 27 | 08MG022 is Harrison River below Morris Creek with no HYDAT discharge; 0 on every one of its 1,400 days | true: HYDAT 20260717 names it so and holds 0 rows of daily flow for it; the day count is #339's |
| 28 | #325's inputs script drops such a record itself | true: `scripts/temp_flow_inputs.R` line 65 on the branch |
| 29 | #339 was filed by #325's work, which no move carries | true: #325 is a single |
| 30 | the three report paths and `scripts/temp_flow_lib.R` | all exist on the branch |
| 31 | `CLAUDE.md`'s "Station flow after HYDAT"; `research/station_flow_departure.md` | both exist; the file describes the provisional source |
| 32 | Touches: "the last seven" | true: seven files follow the test file; #341's body says the same |
| 33 | Touches against #339's body (help, the inputs script) | covered |

Section 56:

| # | statement or count | verdict now |
|---|---|---|
| 34 | `lake` computed against the refused candidate's upstream area | true: `up <- picked$upstream_area_km2` |
| 35 | 08KD001 `TRUE`, 08EC014 `FALSE`; knowledge now sets `NA` | true: #345's body and knowledge's script |
| 36 | wet's analyses read `lake` only on accepted snaps; the snap-sweep diagnostic compares it for every station; its tracked report lists only an accepted one | true: `data/checks/station_snap_sweep_20260717.txt` lines 203-205 list 08KD006, accepted |
| 37 | Touches: three files | the three files exist; #345 names no other |

Section 57:

| # | statement or count | verdict now |
|---|---|---|
| 38 | the header's `**Issues:**` list names no #274; the "A dataset with no time column" paragraph cites it | true at HEAD (line 3; line 172) |
| 39 | between #266 and #279 | true: the two are adjacent in the list |
| 40 | found in the review of move 34's merge | #344's body: the review of a merge of v0.13.0 into #291's (move 34's) branch; the wording can be read that way, and the consequence (a move other than 34) holds |

Closed list:

| # | statement or count | verdict now |
|---|---|---|
| 41 | #294 closed by PR #340, which carried batches 44 and 50 | true: Order rows 44 and 50 name #294 |
| 42 | #276 by PR #340 (batch 44); #312 by PR #340 (batch 50) | true |

Placement:

| # | statement or count | verdict now |
|---|---|---|
| 43 | every open issue placed once | `backlog_moves.sh unplaced` over the 53 open issues prints #346 alone (exempt) |
| 44 | lanes: 18 `CLASH` lines | true: 18 now |

Umbrella bodies (#341, #308, new text):

| # | statement or count | verdict now |
|---|---|---|
| 45 | #341: batch order 51, 52, 56, 53; waits on PR #337 and on moves 34, 37, 38, 40, 41, 42 | true; matches the Moves row (merged moves kept, as item 21) |
| 46 | #341 batch 52, 56 text, Touches and gates | agree with the file |
| 47 | #308: one phase per batch (48, 57); batch 57 text | agree with the file; members print #302, #249 under 48 and #344 under 57 |

Copies of facts the pass changed, outside its new text:

| # | statement or count | verdict now |
|---|---|---|
| 48 | the single for #325 (line 1305): "Move 45 waits on its merge." | true, but now one of two: finding 2 |
| 49 | Phase 1 step 8 in `task_plan.md`, "move 45 opens if PR #337 has merged" | a ticked plan step; the step ran and PR #337 had not merged; no finding |

Private names: none in the new text of `planning/backlog.md` or the two bodies. The resume block in `progress.md` names a home-relative checkout path, as 56 files already in the repo's planning archive do; not flagged.

## Findings

- **[severity: bug]** `planning/backlog.md`:199 (the new `**Verified:**` paragraph): "reads `wet_station_snap()`'s `lake` ... and `wet_station_daily()`, so batch 56's choice and #339's reach it". knowledge's merged script reads `wet_station_daily()` only with `sources = "hydat"`, approved days only, and its header gives the open wet issue on all-zero provisional records as the reason. So #339's choice, which changes what the provisional reader returns, changes nothing that script reads; batch 56's choice does reach it. The script has read HYDAT only since its first commit (2026-12-16 14:35 UTC), so the claim was wrong at the park too, written from the issue's account rather than the code. Reword so #339 is the reason the work reads approved days only, not something that reaches it (for example: "batch 56's choice reaches it; it reads `wet_station_daily()`'s HYDAT days only because of #339; either choice leaves its workaround harmless"). The park's `findings.md` line ("#339's change helps it") is the historical record and stays.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** `planning/backlog.md`:1305 (the single for #325, not edited by the pass): "Move 45 waits on its merge." The pass made move 44 wait on PR #337 too (Moves row 44; `prwaits` prints both), so this hand-written copy of "what waits on PR #337" now names one of the two. It is true, not false, but whoever reads #325's line when PR #337 merges learns of one move. Make it "Moves 44 and 45 wait on its merge."
  - **Rule:** code-check.md "Written data outlives the fix"

index, diff and changed files read from file
