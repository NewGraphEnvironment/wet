# Task: Backlog sweep 2026-12-16 (#346)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 0 new moves, 2 new batches, 0 closures, 56/56 placed

## Decided at the gate

No plan gate in this pane: this plan is parked for the coordinator's plan gate, which never passes a sweep plan; the owner's yes to this report is the go. The placements below follow the sweep's own rules (an issue filed after the last pass joins the open move whose batches touch its files; batching pays for a shared cost), decided in the plan:

- #339 joins batch 52 (move 44), not a batch of its own: it edits `R/wet_station_daily.R`, which batch 52 edits, and its count of all-zero provisional stations is the same read of the archive's provisional discharge by station that batch 52 makes for the day stamps.
- Move 44's state goes from `open` to `**waiting** on PR #337` (the Plan review's finding 1): on #325's branch `R/wet_station_daily.R` is one of the files its inputs cache is keyed on, so batch 52's edits follow that merge; `/gh-pr-merge` opens the move when PR #337 merges.
- #345 is a new batch 56 in move 44, not a single: its edit under `R/` must land before batch 53's donor rerun (that cache is keyed on every file under `R/`), the reason batch 52 sits in the same move, and no other open move touches `R/wet_station_snap.R`.
- #344 is a new batch 57 in move 42, not a move of its own: a one-line research-file edit is not worth an umbrella, and move 42 already writes up the catchment tree, whose Postgres load (#274) the line cites. Found in the review of move 34's merge, so it joins a move other than move 34 (done anyway).
- No research issue: the research check flags the same seven files as the last pass, each settled by an earlier pass.
- No closure: nothing open has lost its last ask since the last pass's go (move 34's merge closed its umbrella and members; #325 closes by its own PR #337).

## The report

### Proposed closures

None.

### The moves and their batches (changes only)

No new move. Two moves grow; their models stay.

**Move 44, #341** (opus, unchanged: multi-file code with real design choices), batches 51, 52, 53, 56 (7 issues, was 5), built in the order 51, 52, 56, 53. Its state changes from `open` to `**waiting** on PR #337`, beside its existing waits on moves 34, 37, 38, 40, 41 and 42:

- **Batch 52, renamed "The UTC-7 stations' day stamps and all-zero records in the readers"**: #317, #319, and now **#339**. Gates at move 44's plan (the owner's, new): an all-zero provisional record dropped by the reader, flagged in `status`, or documented, since each changes or explains what `wet_station_daily()` returns; and whether #325's input chain reruns on the provisional archive as it then stands (its numbers can move) or its three reports stay as #325's record while move 45 rebuilds the inputs; plus the existing one (a day-off label fix goes to the owner). It follows PR #337's merge: there `R/wet_station_daily.R` keys #325's inputs cache, so any edit to the reader, the comment fix included, stales `data/checks/temp_flow_inputs_20260717.txt`, `data/checks/temp_flow_recover.txt`, `data/checks/temp_flow_20260717.txt` and the cache move 45 reads. Touches gain `man/wet_station_daily.Rd`, `tests/testthat/test-wet_station_daily.R`, and, only where the gates' choices reach them, `CLAUDE.md` ("Station flow after HYDAT"), `research/station_flow_departure.md`, `scripts/temp_flow_inputs.R`, `scripts/temp_flow_lib.R` and the three reports. Its `headless` cell goes from `likely` to `—`.
- **Batch 56 (new), "The lake flag on a refused snap"**: **#345**. Gate (the owner's): `lake = NA` where `accepted` is `FALSE`, or `?wet_station_snap` saying `lake` describes the snapped candidate. No wet output moves: wet's analyses read `lake` only on accepted snaps, and the snap-sweep diagnostic, which prints it for every station, lists only an accepted one in its tracked report. A caller outside wet reads it (knowledge's low-flow work, which already sets it to `NA` on a refused snap, so either choice leaves that harmless). Touches `R/wet_station_snap.R`, `man/wet_station_snap.Rd`, `tests/testthat/test-wet_station_snap.R`. Lands before batch 53 so the donor cache is built once.
- **Batch 53**: its text and Order row now say the donor cache is rebuilt once, after batches 52 and 56.

**Move 42, #308** (sonnet, unchanged: doc and research edits with tests in place), batches 48, 57 (3 issues, was 2):

- **Batch 57 (new), "The discharge file's header"**: **#344**. The `**Issues:**` list in the header of `research/discharge_publish.md` gains #274, between #266 and #279; nothing else. Gate: none. `headless`: likely. Touches `research/discharge_publish.md`.

### Ranked top three

No recurrence among the new issues. The chain runs through `CLAUDE.md`, so most open moves wait on one another:

1. **Move 37** (#294, in flight; its pull request PR #340 is open): its merge frees move 38 and, down the chain, 40, 41, 42 and 44.
2. **Move 38** (#295): next on lane G once move 37 merges; moves 40, 41, 42, 44 and 45 wait on it.
3. **Move 40** (#299): GEOGLOWS scored at the gauges and the prior-art re-read (#265, the one research file flagged by age); move 25 waits on it as well as on move 24 (#240, in flight).

#325's pull request (PR #337) merging opens move 45's wait.

### The lanes the pass makes

`backlog_moves.sh lanes` over the draft prints no `LANES-NEW` line: every `CLASH` it lists the current file already prints, and the files the pass adds to move 44 and move 42 (`R/wet_station_snap.R`, its help and test, `man/wet_station_daily.Rd`, `tests/testthat/test-wet_station_daily.R`, `research/station_flow_departure.md`, the `temp_flow` scripts and reports, `research/discharge_publish.md`) are touched by no other open move. No `waits on` cell changes; move 44's state cell gains its wait on PR #337 (above). No older Touches line narrows.

### Research issues

None proposed. The research check flags seven files, the seven the last pass found: `water_balance_method.md`, `chinook_sites.md`, `discharge_publish.md`, `station_sources.md`, `station_temperature_fill.md` and `temperature_bayesian_alignment.md` by words alone, each organised by topic and verified since 2026-11-27; `runoff_prior_art.md` by age, which is #265's in batch 46.

### Umbrella edits (no new umbrella)

The new sections below are shown indented inside this list; the build pastes them at column 1, since a heading indented by two spaces is no heading to the member re-check, and #345 would read as a batch 52 member.

**#341 (move 44)**, edited in place:

- The title stays (members are read from the body's batch headings, not the title).
- The **If we do it** sentence ends: "...; and the departure scripts read the two joined gauges' own 1981–2010 baselines into recent years; a provisional discharge record that is 0 on every day is dropped, flagged or documented, so a caller can tell it from flow; and `wet_station_snap()`'s `lake` on a refused snap is `NA` or documented as the snapped candidate's." The **If we never do** sentence ends: "..., a departure at Corkscrew or Five Mile Creek is read from donors alone, a level-only gauge's provisional record reads as a dry stream with nothing saying so, and a refused snap carries a `lake` flag computed for another stream with nothing saying so." Either option of each gate satisfies both.
- The order line reads "batches in the order 51, 52, 56, 53. It waits on PR #337 (#325's pull request), whose inputs cache is keyed on `R/wet_station_daily.R`, and on moves 34, 37, 38, 40, 41 and 42 (...as now)".
- `## Batch 52` is retitled "the UTC-7 stations' day stamps and all-zero records in the readers"; its **Why here** gains: "#339 joins them: `wet_station_daily()` returns 08MG022's provisional discharge (Harrison River below Morris Creek, no HYDAT discharge) as 0 on every one of its 1,400 days, most likely a level-only gauge. The same read of the archive's provisional discharge by station counts the stations whose every day is 0, and the reader drops them, flags them in `status` or documents the case. #325's inputs script drops such a record itself, and on its pull request `R/wet_station_daily.R` keys that script's inputs cache, so once it merges any edit here, the comment fix included, stales #325's three reports and the cache move 45 reads: this batch follows that merge, and its plan says whether that filter stays. If #339 is documented or flagged, the text also goes where wet describes the provisional source." Its **Touches** gain `man/wet_station_daily.Rd`, `tests/testthat/test-wet_station_daily.R`, `CLAUDE.md`, `research/station_flow_departure.md`, `scripts/temp_flow_inputs.R`, `scripts/temp_flow_lib.R`, `data/checks/temp_flow_inputs_20260717.txt`, `data/checks/temp_flow_recover.txt`, `data/checks/temp_flow_20260717.txt` (the last eight only where the gate's choices reach them). Its **Decided at the gate** reads: "the owner's: an all-zero provisional record dropped, flagged in `status` or documented, since each changes or explains what `wet_station_daily()` returns; whether #325's input chain reruns on the archive as it then stands or its reports stay as #325's record; and, if the label check finds days labelled a day off, that fix, which changes what `wet_station_daily()` returns at those stations, goes to the owner too." Its members table gains `| #339 | wet_station_daily() returns an all-zero provisional discharge record as flow (08MG022) |`, on the line directly under #319's row (a blank line ends the table).
- Batch 53's **Why here** ends "rebuilds the donor cache once, after batches 52 and 56".
- A new section after batch 52:

  ```markdown
  ## Batch 56: the lake flag on a refused snap

  **Why here:** #345: `wet_station_snap()` returns `lake` for a station whose snap it refused (`accepted = FALSE`), computed against the refused candidate's upstream area without reading `accepted`, so it can be `TRUE` or `FALSE` for a stream the gauge is not on. wet's analyses read `lake` only on accepted snaps (the snap-sweep diagnostic prints it for every station, and its tracked report lists only an accepted one), so no wet output moves; a caller outside wet reads it. The edit is under `R/`, so it lands before batch 53 reruns the donor test, whose cache is keyed on every file there, as batch 52's edits do.

  **Touches:** `R/wet_station_snap.R`, `man/wet_station_snap.Rd`, `tests/testthat/test-wet_station_snap.R`

  **Decided at the gate (the owner's):** `lake = NA` where `accepted` is `FALSE`, or `?wet_station_snap` saying `lake` describes the snapped candidate and means something only where `accepted`.

  | issue | title |
  |---|---|
  | #345 | wet_station_snap() sets lake on a snap it refused |
  ```

**#308 (move 42)**, edited in place (the title stays):

- The **If we do it** sentence ends "..., and a comparison of the two published trees shows each segment has one point in both; and the discharge research file's header names every issue it cites." The **If we never do** sentence ends "..., and nobody has read the two published trees side by side; and that header's issue list stays one short."
- "Run `/planning-init <this issue>`: one phase, one PR." reads "one phase per batch (48, 57), one PR."; the waits sentence is unchanged.
- A new section after batch 48:

  ```markdown
  ## Batch 57: the discharge file's header

  **Why here:** #344: the `**Issues:**` list in the header of `research/discharge_publish.md` names no #274, though its "A dataset with no time column" paragraph (the catchment traits loaded into Postgres) cites it. Add it in order, between #266 and #279, and touch nothing else. Found in the review of move 34's merge, so it joins a move other than that one: this move writes up the catchment tree's reader.

  **Touches:** `research/discharge_publish.md`

  **Decided at the gate:** nothing for the owner.

  | issue | title |
  |---|---|
  | #344 | research/discharge_publish.md: header's Issues list omits #274 |
  ```

### The placed count

Frozen set: 56 open issues, counted on the draft: 35 in moves (10 open umbrellas and 25 batch members, #339, #344 and #345 among them newly; none was left open in a ticked batch), 20 singles, 0 closed or transferred, 0 on a track (the provenance track's wet member, #161, is closed), and this sweep's own issue, #346, exempt on the `**Verified:**` line. `backlog_moves.sh unplaced` over the draft and the frozen set prints #346 alone.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass (on the owner's yes)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5 (re-list against the frozen set, apply each `GO-CLOSED` / `GO-NEW` / `GO-MERGED` as a fact), then write the pass into `planning/backlog.md` exactly as the draft this plan reports (the script in `findings.md` under "The draft's changes" reproduces it from the file at 33f396ea), with `SWEEP_ISSUE=346` in the coverage check; then step 6: draft the two edited umbrella bodies to `$GD/umbrella_341.md` and `$GD/umbrella_308.md` from the live bodies plus the edits above (after the go stamp), `UMBRELLAS=2`, and scan the file and both drafts
- [x] Step 7: no umbrella is filed; the two bodies' new `## Batch` headings at column 1, each new member row directly under its table's last row; edit #341 and #308 with `gh issue edit <N> --body-file` from the scanned drafts, then run the tick check on a copy, the lanes and the model read over `planning/backlog.md`; no closure, so no closure comment
- [x] Step 8 on this branch, never the default branch: `prwaits`/`unwait` (move 45 opens if PR #337 has merged), commit `planning/backlog.md`
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [x] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #346` outside any code span (no closures to add)

## Validation

- [x] Tests pass (no code changes; the sweep's own checks: coverage, tick on a copy, lanes, model)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: step 5's coverage check (every frozen issue placed, #346 exempt); the tick check on a copy (every open move ticks cleanly, including the two grown ones); `lanes` prints no `CLASH` the report did not name (one exception, from review round 4: batch 52's conditional Touches gained `research/station_temperature_fill.md`, which adds `CLASH 23 44`, already ordered since move 23 waits on move 45 and move 45 on move 44; `findings.md` records it); the model read names a rubric word for every open move; step 6's scan is clean on the file and both umbrella drafts; `members_check.sh --list` on the edited #341 reading #339 under batch 52 and #345 under batch 56, and on #308 #344 under batch 57.
