# Findings — Backlog sweep 2026-12-07 (#305)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What the read found (2026-12-07, at 9018a94)

- Open issues: 52; placed nowhere in `planning/backlog.md`: #301, #302 and this issue.
- #301 (filed 2026-12-07 by move 36's session, split from it): move 36's pull request, PR #303, rewords the eight archive READMEs and adds a `CLAUDE.md` line for new ones (the owner's answers at move 36's gate, 2026-12-07, written in its issue body). The rest of the archive is #301's, with its own "to decide first" question. No comments.
- #302 (filed 2026-12-07 by move 39's session): move 39's branch sources `scripts/segment_traits_lib.R` from `scripts/air_publish.R` and adds it to `air_code_files`; its Phase 2 (the air rebuild) has not run. So an edit to that lib stales both trees' code lists, which is #302's own point. No comments.
- Moves in flight: 33 (PR #290), 35 (PR #304), 36 (PR #303), 39 (branch pushed, no PR). Move 26's claim still names its first, merged branch, as the last pass found.
- The research check flags eight files; seven are the last pass's, settled there; `research/station_water_temperature.md` is new (words 3,017; header date 2026-10-06, its logger and duckdb sections re-verified 2026-11-27 to 2026-12-04). #113 names it for the duckdb note and #215 for the logger rows; no open issue covers its archive, junk-reading, days or baseline sections.
- Open issues and pull requests across the organisation on the trees' points, the catchment upload and the archive's wording: none outside this repository.
- Move 35's pull request (PR #304) also edits `CLAUDE.md`, a new script and its check report and adds its archive; move 39's branch adds a point comparison script, lib and test, and its plan's last phase edits `CLAUDE.md` and `research/catchment_traits_segments.md` and archives. Neither batch's Touches line named them; this pass adds them (as the 2026-12-04 pass did for move 33), so the moves not yet started that edit them wait on 35 and 39.
- Lanes on the draft after that: every clash is ordered by a wait except the three pairs among moves 35, 36 and 39, all in flight, whichever merges second taking `main` in; `UNKNOWN` none.
- The public scan (`public_leak_scan`) reads the draft clean; a report path with a year in it was read as a project name, so batch 48 names its report in words.
- #244, #258 and #265 are members of ticked batch 33 still open; batch 46's prose places them (move 40 closes them).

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
#223
#227
#232
#239
#240
#241
#242
#244
#245
#246
#249
#252
#253
#258
#263
#265
#274
#276
#277
#279
#280
#282
#283
#284
#285
#291
#292
#293
#294
#295
#296
#297
#299
#301
#302
#305

## Draft of the pass

Each block below goes into `planning/backlog.md` where its heading says; `#9001` is move 41's umbrella and `#9002` move 42's, replaced by the filed numbers at step 7. The `**Verified:**` paragraph's "a consolidate and re-verify issue is proposed" becomes "filed as #N" or "not filed (the owner, <date>)".

### Before "How to use this file:"

```markdown
**Verified:** 2026-12-07 against 52 open issues · **Produced by:** a read of every open issue the file did not
place (#301, split from move 36; #302, filed by move 39) and their comments · each premise read against the tree at
9018a94 and against the branches of moves 36 and 39 (#301: move 36's pull request, PR #303, rewords the eight archive
READMEs and adds a `CLAUDE.md` line for new ones, the owner's answers at its gate on 2026-12-07; #302: move 39's branch
sources `scripts/segment_traits_lib.R` from `scripts/air_publish.R` and adds it to `air_code_files`, and has not rebuilt
the air tree yet, so the edit #302 asks for would stale both trees' code lists) · moves 33, 35, 36 and 39 are in flight
(PRs #290, #304 and #303 open; move 39's branch pushed, its rebuild to run), and batches 41 and 42 gain the files move
39's branch and plan and move 35's pull request edit, so the moves not yet started that edit them wait on moves 35 and 39 · the research check (eight files flagged:
the seven the last pass found, each settled there, and `station_water_temperature.md`, by words and by age: its header
date is 2026-10-06, and only its logger and duckdb sections were re-verified since; #113 and #215 name the file for the duckdb note and the
logger rows only; a consolidate and re-verify issue is proposed) · open
issues and pull requests across the organisation on the air and catchment trees' points and on the archive's wording:
none outside this repository · #305
```

### Moves: rows 33, 34, 37, 38 and 40 replaced, rows 41 and 42 added after row 40

```markdown
| - [ ] 33 | #280 | 38: the catchment traits in Postgres (1 issue) | open | O | 32, 34, 35, 36, 37, 38, 39, 40 | opus |
| - [ ] 34 | #291 | 39, 40: diagnostics on the blended fit, the bundles and reports on the blended build (2 issues) | **waiting** on the upload of move 28's publish BUILD, the owner's | D | 28, 35, 36, 39 | fable then opus |
| - [ ] 37 | #294 | 44: the temperature baseline rerun on the screened fill (1 issue) | open | G | 34, 35, 36, 39 | opus |
| - [ ] 38 | #295 | 45: the temperature baseline on the logger pool (1 issue) | open | G | 35, 36, 37, 39 | opus |
| - [ ] 40 | #299 | 46: GEOGLOWS scored at the gauges, the terra wording, the prior-art re-read: move 29's second pull request (1 issue) | open | L | 29, 34, 35, 36, 37, 38, 39 | opus |
| - [ ] 41 | #9001 | 47: the rest of the archived planning text (1 issue) | open | P | 33, 34, 35, 36, 37, 38, 39, 40 | sonnet |
| - [ ] 42 | #9002 | 48: the shared point said in the catchment lib, the two trees' points compared (1 issue) | **waiting** on the uploads of the catchment tree and of the air tree rebuilt by move 39, the owner's | Q | 33, 34, 35, 36, 37, 38, 39, 40, 41 | sonnet |
```

### Order: rows 47 and 48 added after row 46

```markdown
| 47 | #9001 | the rest of the archived planning text: #301 | 1 | the owner's: whether to reword at all, or the rule for new archive READMEs is enough; if reworded, which classes and whether archives written after it are in scope | — | one wording pass over the archive, after move 36's READMEs |
| 48 | #9002 | the shared point said in the catchment lib, the two trees' points compared: #302 | 1 | whether the comment goes in `scripts/segment_traits_lib.R`, which stales both trees' code lists, or stays in `CLAUDE.md` and the research files; the comparison standalone or built on move 39's point comparison | — | both asks wait on the two trees' uploads and read both published trees |
```

### Batch 41's and batch 42's Touches lines replaced

```markdown
**Touches:** `scripts/air_publish.R`, `scripts/air_publish_lib.R`, `tests/testthat/test-air_publish_lib.R`, `scripts/segment_traits_lib.R`, `research/air_temperature_segments.md`, and the air build's two check reports for 2025 (its publish report and its station check); `scripts/air_point_compare.R`, `scripts/air_point_compare_lib.R`, `tests/testthat/test-air_point_compare_lib.R`, `CLAUDE.md`, `research/catchment_traits_segments.md`, a new `planning/archive/2026-12-issue-296-air-point-datum/`, and its point comparison's report (the last seven added by the pass of 2026-12-07 from move 39's branch and its plan's last phase; the moves not yet started that edit them wait on it)
**Touches:** `research/discharge_publish.md`, `scripts/discharge_network_join.R`, `CLAUDE.md`, a new `planning/archive/2026-12-issue-292-discharge-minimal-network-join/`, and the join's check report (the last four added by the pass of 2026-12-07 from move 35's pull request, PR #304; the moves not yet started that edit them wait on it)
```

### Before `## Singles`

```markdown
### 47. The rest of the archived planning text

- [ ] Carried by move 41, #9001

#301 is the remainder of move 36's pass, which reworded the eight archive READMEs that named an internal checker or the
repository holding it: lines in archived planning files, mostly the working and review records of each issue, that name a
checker or helper script or the repository holding them (at least 115 lines in 61 files), and local filesystem paths (at
least 141 lines in 85 files), counted on 2026-12-06 by a search that misses some forms; not counted, other internal tools
and scripts named by name, machine names and local config files (some READMEs among them) and internal commands;
`planning/backlog.md` and a hand-written line of `CLAUDE.md` name that repository too. Split from move 36, so it joins a
move other than that one, and waits on it for the archive and `CLAUDE.md`. A no at its gate closes #301 with the owner's
words, and the move is ticked with #301's address in place of a pull request's.

**Touches:** `planning/archive/`, `planning/backlog.md`, `CLAUDE.md`

Gate (the owner's): whether these records are worth rewording at all, since git history keeps the old wording either
way, or the rule for new archive READMEs is enough; if reworded, which classes, and whether archives written after it are
in scope.

### 48. The shared point said in the catchment lib, and the two trees' points compared

- [ ] Carried by move 42, #9002

#302 is move 39's follow-up: once the catchment tree is uploaded, `scripts/segment_traits_lib.R` says that the air build
reads `trait_point_pipeline`, and the two published trees' `point_x` and `point_y` are compared segment for segment
through `wet_catalog()` (expected: none differ). Filed by move 39, so it joins a move other than that one, and waits on
it for the rebuilt air tree; it waits on the owner's two uploads. Since move 39 the lib is in both trees' code lists, so a
comment in it stales both.

**Touches:** `scripts/segment_traits_lib.R`, `CLAUDE.md`, `research/catchment_traits_segments.md`, `research/air_temperature_segments.md`, `scripts/air_point_compare_lib.R`, `tests/testthat/test-air_point_compare_lib.R`, a new `scripts/segment_point_trees.R`, and its check report under the checks folder

Gate: the comment in the lib (stales both trees' code lists, so each republish reruns its BUILD) or the sentence left
to `CLAUDE.md` and the research files, where move 39's last phase puts it; the comparison as a committed script and
report, standalone or built on move 39's point comparison lib.
```

## Umbrella body: move 41

**Title:** Backlog move 41: The rest of the archived planning text

```markdown
**If we do it:** the archived planning records read cleanly for an outside reader, past the eight READMEs move 36 reworded. **If we never do:** lines in archived working and review records keep naming internal tooling and local paths a reader of this repo cannot open, which is harmless but confusing, and git keeps the old wording either way.

Order: `planning/backlog.md`, move 41. Run `/planning-init <this issue>`: one phase, one PR. It waits on moves 33, 34, 35, 36, 37, 38, 39 and 40, which also edit `CLAUDE.md` (and, for 33, 35, 36 and 39, `planning/archive/`). A no at its gate closes #301 with the owner's words, and the move is ticked with #301's address in place of a pull request's.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 41, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 47: the rest of the archived planning text

**Why here:** one wording pass over the archive, after move 36's READMEs, no rerun and no code. Counted on 2026-12-06 by a search that misses some forms: at least 115 lines in 61 files name a checker or helper script or the repository that holds them, and at least 141 lines in 85 files hold local filesystem paths. Not counted: other internal tools and scripts named by name, machine names and local config files (some READMEs among them) and internal commands. `planning/backlog.md` and a hand-written line of `CLAUDE.md` name that repository too. Split from move 36, so it joins a move other than that one.

**Touches:** `planning/archive/`, `planning/backlog.md`, `CLAUDE.md`

**Decided at the gate:** whether these records are worth rewording at all, or the rule for new archive READMEs is enough (the owner's); if reworded, which classes, and whether archives written after it are in scope.

| issue | title |
|---|---|
| #301 | Archived planning files still name internal tooling and local paths outside the reworded README lines |
```

## Umbrella body: move 42

**Title:** Backlog move 42: The shared point said in the catchment lib, and the two trees' points compared

```markdown
**If we do it:** the file that holds the datum step both trees' segment points use says so, and a comparison of the two published trees shows each segment has one point in both. **If we never do:** only `CLAUDE.md` and the research files say the lib is shared (once move 39 writes it there), and nobody has read the two published trees side by side.

Order: `planning/backlog.md`, move 42. Run `/planning-init <this issue>`: one phase, one PR. It waits on the owner's uploads of the catchment tree and of the air tree move 39 rebuilds, and on moves 33, 34, 35, 36, 37, 38, 39, 40 and 41 (`CLAUDE.md`; with 39 also `scripts/segment_traits_lib.R`, the point comparison lib and both trees' research files; with 33 `research/catchment_traits_segments.md`).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 42, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 48: the shared point said in the catchment lib, and the two trees' points compared

**Why here:** both asks wait on the two trees' uploads and read both published trees. Since move 39, `scripts/air_publish.R` sources `scripts/segment_traits_lib.R` for `trait_point_pipeline`, and the lib is in both `trait_code_files` and `air_code_files`, so a comment in it stales both trees. The comparison reads `segment_traits` and `segment_cell` through `wet_catalog()` and counts the segments whose `point_x` or `point_y` differ (expected: none). Filed by move 39, so it joins a move other than that one.

**Touches:** `scripts/segment_traits_lib.R`, `CLAUDE.md`, `research/catchment_traits_segments.md`, `research/air_temperature_segments.md`, `scripts/air_point_compare_lib.R`, `tests/testthat/test-air_point_compare_lib.R`, a new `scripts/segment_point_trees.R`, and its check report under the checks folder

**Decided at the gate:** the comment in the lib (each tree's next republish then reruns its BUILD), or the sentence left to `CLAUDE.md` and the research files, where move 39's last phase puts it; the comparison as a committed script and report, standalone or built on move 39's point comparison lib.

| issue | title |
|---|---|
| #302 | After the catchment tree's upload: say in segment_traits_lib.R that the air build reads its constant, and compare the two trees' points |
```

## Research issue body

**Title:** Consolidate and re-verify research/station_water_temperature.md: the archive, junk readings, days and the baseline

```markdown
**If we do it:** the station water temperature file says what the reader does today, once, each section dated when it was last read against the code. **If we never do:** its first sections keep a date of 2026-10-06, from before the read became ordered and two logger series joined the reader, and a reader cannot tell which statements still hold.

The research-file staleness check flags `research/station_water_temperature.md` by length (3,017 words) and by age: its header date is 2026-10-06, and only "Logger records" (2026-11-27), "The Upper Bulkley loggers" (2026-12-04) and the duckdb note (2026-12-03) were re-verified since. #113 owns the duckdb note's revision and #215 the logger rows; this issue leaves both to them.

Done when:

- "The archive", "Junk readings and the `valid` range", "Days" and "Baseline" are read against `R/wet_temp_daily.R`, `R/wet_window_stats.R` and the archive's `canonical/Parameter=5/` as they stand, each statement corrected or confirmed, and each section dated.
- The figures from `scripts/temp_coverage.R` (`data/checks/temp_coverage_report.txt`) and `scripts/temp_day_boundary.R` (`data/checks/temp_day_boundary_report.txt`) are held to those reports, and the plan says whether either is rerun.
- "Not yet done" names what is still open by its issue (PCIC's water temperature is #219), and what a later section supersedes is cut, so the file states the current reader once.
- The header's `**Verified:**` line carries the new dates.

Filed by the backlog sweep of 2026-12-07 (#305); the next sweep places it in a move.
```
