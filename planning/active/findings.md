# Findings — Backlog sweep 2026-12-14 (#315)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What the pass read (2026-12-14)

- 52 open issues, the same 52 at step 1 and at step 4's re-list. `backlog_moves.sh unplaced` named #315 (this sweep)
  and #312 only.
- #312: filed 2026-12-14T00:12Z, after the last pass's report and before its build filed #313 at 02:43Z (the last pass's archive records it as `GO-NEW`, left for
  this pass). No comments. Its body names move 43 (#309), which "leaves these two places alone on purpose", and moves 34,
  37, 38 and 40 as the open moves that also edit `research/README.md`.
- Premise at cefa3c0: `CLAUDE.md` line 99 says `canonical/Parameter=5/` reaches "306 stations ... (measured 2026-10-03,
  #36)"; `research/station_water_temperature.md` "The archive" says 306 stations to 2026-10-01, and its duckdb note says
  344 stations over 2002–2025, read 2026-12-03; `research/README.md`'s row for the file names the archive, junk readings,
  days, coverage and the repeatable read, and no logger section.
- Nothing merged since the last pass but PR #314 (the last pass itself). The one open pull request is PR #290 (move 33),
  held until the uploads. At 15:50Z both free moves were in flight: #313 claimed on
  `313-backlog-move-43-the-station-water-temper` (tip 6f95b9fd, a parked plan), and #242 claimed again on
  `242-backlog-move-26-a-newer-provincial-pin-h` (tip 9db3764d, a parked plan pushed 04:28Z).
- Move 43's parked plan says its build posts the re-read's station count, its read date and the tidyhydat version on
  #312, and names in its pull request body which sentences of `CLAUDE.md` and `research/README.md` the re-read made stale
  (it lists `CLAUDE.md`'s station water temperature paragraph, line 62, beside line 99). It reruns both reports, so the
  count batch 50 takes is the rerun's, not 344.
- Research check: the same eight files as the last pass, each settled there.
- The archive's repository has open: provisional daily flows changed after archiving; `sync-data.R --delete`; a hex
  sticker; reading ECCC's `mdb`; a CLAUDE.md sync. None changes the temperature read or the two pointer lines.
- `backlog_moves.sh free` (current file): move 26 (#242, lane B, opus) and move 43 (#313, lane R, sonnet); `next`:
  move 26.

## Draft text

### The `**Verified:**` block (inserted before "How to use this file")

```markdown
**Verified:** 2026-12-14 against 52 open issues · **Produced by:** a read of every open issue the file did not place
(#312, filed on 2026-12-14 after the last pass's report and before its build filed move 43's umbrella, and naming move 43's
member, whose batch leaves `CLAUDE.md` and the research index alone) and its comments · its premise read against the tree at cefa3c0 (`CLAUDE.md`'s "Data Sources" gives the
water temperature archive 306 stations, measured 2026-10-03, while `research/station_water_temperature.md`'s duckdb note
read 344 stations over 2002–2025 on 2026-12-03; the file's row in `research/README.md` names none of its logger sections)
· nothing merged since the last pass but its own pull request (PR #314) · the open moves' claims: moves 26 and 43 are
claimed, each with a plan parked on its branch; move 33's pull request (PR #290) is held until the two trees' uploads ·
the research check (the same eight files flagged as the last pass
found, each settled there) · open issues and pull requests across the organisation on the station water temperature
archive: the archive's repository has nothing new since the last pass, and its two open issues on the subject (a sync that
could delete prefixes held only in the bucket, provisional flows changed after archiving) change nothing in the
temperature read · #315
```

### Move 37's row, replacing the current one

```markdown
| - [ ] 37 | #294 | 44, 50: the temperature baseline rerun on the screened fill, the station water temperature pointers (2 issues) | open | G | 34, 36, 39, 43 | opus |
```

### The `## Order` row, after row 49

```markdown
| 50 | #294 | the station water temperature pointers: #312 | 1 | — | likely | two water temperature pointer lines in the files batch 44 edits for the same subject, `CLAUDE.md` and `research/README.md`; they read the file move 43 re-reads, so the move waits on it |
```

### Batch 50's section, after batch 49's, before `## Singles`

```markdown
### 50. The station water temperature pointers

- [ ] Carried by move 37, #294

#312 takes the water temperature archive's station count and its read date from `research/station_water_temperature.md`,
as move 43 leaves it, into `CLAUDE.md`'s "Data Sources" line, which gives 306 stations measured 2026-10-03, and rewrites
the file's row in `research/README.md` to name its logger sections. It takes its figures from move 43's merged file and
from the count move 43 posts on #312, and covers any other `CLAUDE.md` sentence on the archive that move 43's pull request
names as stale, so move 37 waits on move 43. Filed after the last pass's report and naming move 43's member, so it joins
a move other than move 43. Move 34 edits both files
first, for the water balance, and shares nothing else with it; move 37 edits both for the water temperature baseline
(batch 44), so it carries the batch. Moves 38 and 40 edit `research/README.md` too and wait on move 37, so they rebase on it.

**Touches:** `CLAUDE.md`, `research/README.md`

Gate: none for the owner.
```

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
#312
#313
#315
