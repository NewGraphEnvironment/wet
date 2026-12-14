# Findings — Backlog sweep 2026-12-12 (#311)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be
started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the
sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then
writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request
that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its
comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What the read measured (2026-12-13, tree at 27dab75)

- Open issues: 50. Unplaced by `backlog_moves.sh unplaced`: #309 and #311 (this sweep, exempt by number).
- Merged since the last pass's go (2026-12-11): PR #306 (2026-12-11T23:16Z), which that pass records, and its own pull request (PR #310).
- #309's premise: `research/station_water_temperature.md` dates its first four sections 2026-10-06 (header line);
  `R/wet_temp_daily.R` last changed at 81c639c0 (2026-12-05); `data/checks/temp_coverage_report.txt` last changed at
  488c62a9 and `data/checks/temp_day_boundary_report.txt` at 72daec00, both on 2026-10-06. The scripts behind them,
  `scripts/temp_coverage.R` and `scripts/temp_day_boundary.R`, exist. The research check counts the file 3,017 words
  (`wc -w`: 3,364).
- Claims: `in-flight` on #311 (this sweep), #280 (move 33, PR #290 open, built and held) and #242 (move 26). #242's claim
  names `242-backlog-move-26-a-newer-provincial-pin-h`, tip 14b698e1 (2026-11-28, "Archive the script behind the bar's
  old-pin shares"), an ancestor of `origin/main`; no pull request is open from it. `backlog_moves.sh next` names #242,
  so the claim is what stops a dispatch.
- Lanes: the draft with move 43 prints `FREE` for 43 against all eleven open moves; 26 `CLASH` lines in both the current
  file and the draft, so the pass makes none.
- Research check: eight files flagged, the same eight the last pass settled.
- Other repos: the station temperature archive's repository has four open issues, two bearing on the archive (a sync that
  could delete prefixes only the bucket holds; provisional daily flows changed after archiving) and one open pull request (a conventions sync);
  none changes the temperature read. An organisation search on water temperature and the archive found only this
  repository's own issues beside unrelated briefs.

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
#280
#283
#284
#285
#291
#294
#295
#297
#299
#301
#302
#307
#308
#309
#311


## Draft additions to planning/backlog.md

The reviewed draft, as a diff against `planning/backlog.md` at 27dab75 (`#9043` stands in for move 43's umbrella until it is filed: three places, the Moves row, the `## Order` row and the carry line). The build applies it, then the go's changes.

```diff
@@ -128,6 +128,18 @@ note and the logger rows only; a consolidate and re-verify issue is filed as #30
 the organisation on the air and catchment trees' points and on the archive's wording: none outside this repository ·
 #305
 
+**Verified:** 2026-12-13 against 50 open issues · **Produced by:** a read of every open issue the file did not place
+(#309, filed by the last pass) and its comments · its premise read against the tree at 27dab75
+(`research/station_water_temperature.md` still dates its first four sections 2026-10-06, while `R/wet_temp_daily.R` last
+changed on 2026-12-05 and the two reports the file cites were written on 2026-10-06) · the open moves' claims: move 26's
+names the branch of its first pull request (PR #250), merged on 2026-11-28 with no pull request open from it since, so this
+pass releases the claim and move 26 is the next free move; move 33's pull request (PR #290) is built and held until the two
+trees' uploads · nothing merged since the last pass's go but PR #306, which that pass records, and its own pull request (PR #310) · the research check
+(the same eight files flagged as the last pass found, each settled there: `station_water_temperature.md` is the file this
+pass places, and `runoff_prior_art.md` is batch 46's) · open issues and pull requests across the organisation on the station
+water temperature archive: the archive's repository has one open on a sync that could delete prefixes held only in the
+bucket and one on provisional daily flows changed after archiving; neither changes the temperature read · #311
+
 How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
 ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
 A move that waits only on other moves is `open`, with them in `waits on`; `**waiting**` is for
@@ -188,6 +200,7 @@ counts them): run `/backlog-sweep` again, the backlog is not finished.
 | - [ ] 40 | #299 | 46: GEOGLOWS scored at the gauges, the terra wording, the prior-art re-read: move 29's second pull request (1 issue) | open | L | 29, 34, 36, 37, 38, 39 | opus |
 | - [ ] 41 | #307 | 47: the rest of the archived planning text (1 issue) | open | P | 33, 34, 36, 37, 38, 39, 40 | sonnet |
 | - [ ] 42 | #308 | 48: the shared point said in the catchment lib, the two trees' points compared (1 issue) | **waiting** on the uploads of the catchment tree and of the air tree rebuilt by move 39, the owner's | Q | 33, 34, 37, 38, 39, 40, 41 | sonnet |
+| - [ ] 43 | #9043 | 49: the station water temperature file re-read (1 issue) | open | R | — | sonnet |
 
 Tracks are separate efforts, not moves: the cross-repo provenance track, whose wet member is #161
 (labelled `track:provenance`), batched here in batch 3 because #88 and #160 take its names.
@@ -244,6 +257,7 @@ Tracks are separate efforts, not moves: the cross-repo provenance track, whose w
 | 46 | #299 | GEOGLOWS scored at the gauges, the terra wording, the prior-art re-read: #297 | 1 | the plan in the member's body and in move 29's archive; any edit to the registered amendment after the first GEOGLOWS discharge value is read is a dated Amendment 2 | — | one runoff products rebuild on the blended fit serves all three of batch 33's members, after move 34 rebuilds the monthly bundle |
 | 47 | #307 | the rest of the archived planning text: #301 | 1 | the owner's: whether to reword at all, or the rule for new archive READMEs is enough; if reworded, which classes and whether archives written after it are in scope | — | one wording pass over the archive, after move 36's READMEs |
 | 48 | #308 | the shared point said in the catchment lib, the two trees' points compared: #302 | 1 | whether the comment goes in `scripts/segment_traits_lib.R`, which stales both trees' code lists, or stays in `CLAUDE.md` and the research files; the comparison standalone or built on move 39's point comparison | — | both asks wait on the two trees' uploads and read both published trees |
+| 49 | #9043 | the station water temperature file re-read: #309 | 1 | — | likely | one research file re-read against the reader and the archive as they stand; no open move edits it |
 
 ### 1. Province inputs and run comparison
 
@@ -1010,6 +1024,24 @@ Gate: the comment in the lib (stales both trees' code lists, so each republish r
 to `CLAUDE.md` and the research files, where move 39's pull request put it; the comparison as a committed script and
 report, standalone or built on move 39's point comparison lib.
 
+### 49. The station water temperature file re-read
+
+- [ ] Carried by move 43, #9043
+
+#309 re-reads the first four sections of `research/station_water_temperature.md` ("The archive", "Junk readings and the
+`valid` range", "Days", "Baseline") against `R/wet_temp_daily.R`, `R/wet_window_stats.R` and the archive's
+`canonical/Parameter=5/` as they stand, dates each, holds the coverage and day-boundary figures to their reports (the plan
+says whether either reruns), cuts what a later section supersedes, and points "Not yet done" at the issue that holds each
+item. The duckdb note is #113's and the logger rows #215's, and this batch leaves both. Filed by the pass of 2026-12-07; no
+open move edits the file, so it is a move of its own.
+`CLAUDE.md` (its archive figures are dated 2026-10-03) and the file's row in `research/README.md` are left, and the reader's
+code and documentation (`R/wet_temp_daily.R`, `R/wet_window_stats.R`) are read, not edited: a change any of them needs is
+filed as its own issue naming move 43, since open moves edit the first two.
+
+**Touches:** `research/station_water_temperature.md`, `scripts/temp_coverage.R`, `scripts/temp_day_boundary.R`, `data/checks/temp_coverage_report.txt`, `data/checks/temp_day_boundary_report.txt` (the two scripts and their reports only where the plan reruns them)
+
+Gate: none for the owner; whether either report reruns is the plan's, recorded with its reason.
+
 ## Singles
 
 - #14: transboundary flow; no shared cost with any batch.
```
