# Findings — Backlog sweep 2026-12-16 (#346)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## Frozen set

Re-listed at step 4, 2026-12-16 18:26 UTC: 56 open issues, the same 56 step 1 read.

#4
#14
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
#232
#239
#240
#241
#244
#245
#246
#249
#252
#253
#258
#265
#276
#294
#295
#297
#299
#301
#302
#307
#308
#312
#316
#317
#319
#321
#325
#330
#331
#332
#333
#334
#335
#336
#339
#341
#342
#344
#345
#346

## What step 2 measured

- Unplaced at step 1: #339, #344, #345 (and #346, this sweep's own). Each read in full with its comments (none has any).
- #339's premise: `wet_provisional_daily()` (`R/wet_station_daily.R`, line 442 at 33f396ea) returns each provisional day as read, an all-zero record included; batch 52 (move 44) already edits that file. Filed by #325's work (PR #337, open), which no move carries.
- #344's premise: line 3 of `research/discharge_publish.md` lists `**Issues:** #7, ..., #266, #279, ...` with no #274; line 172 ("A dataset with no time column") cites #274. No open move's Touches names the file.
- #345's premise: `wet_snap_lake()` (`R/wet_station_snap.R`, lines 77-118) computes `lake` on every picked candidate without reading `accepted`, which `wet_snap_pick()` (line 146, called at line 68) has already set, so a refused snap carries a flag computed against the refused candidate. wet's analyses that read `lake` (`scripts/wb_stations.R` on `acc`, `scripts/temp_baseline_traits.R` on stations kept only when accepted, the CV and comparison scripts on calibration gauges) read accepted snaps only; `scripts/station_snap_sweep.R` (lines 281, 351) prints `lake` for every station, and its tracked report lists only an accepted one. No open move's Touches names `R/wet_station_snap.R`.
- Reference graph: #339 names #325 (open, PR #337); #344 names #274 (closed); #345 names a knowledge issue (other repo). No new hub.
- Since the last pass: PR #338 (move 34) and PR #343 (the last pass) merged; PR #340 (move 37) and PR #337 (#325) open; #240 (move 24) and #294 (move 37) claimed.
- Research check: the same seven files flagged as the last pass, each settled by an earlier pass; `runoff_prior_art.md` (age) is #265's in batch 46. No research issue.
- Other repos: the water temperature archive's repository has no open issue or PR on its discharge parameter or zero records. knowledge has an open issue and an open PR on low flow in life-stage windows that read `wet_station_snap()`'s `lake` (set to `NA` on a refused snap) and `wet_station_daily()`; either choice in batch 56 leaves that workaround harmless, and #339's change helps it. In public text: words, not numbers.
- On #325's branch (PR #337), `scripts/temp_flow_lib.R`'s `tf_inputs_code` names `R/wet_station_daily.R`, and `tf_inputs_read()` refuses a cache made under other code, so after that merge any edit to the reader stales `data/checks/temp_flow_inputs_20260717.txt`, `temp_flow_recover.txt`, `temp_flow_20260717.txt` and the cache move 45 reads; `scripts/temp_flow_inputs.R` drops a record with no day above 0 itself. Move 44 waits on PR #337 for this (the Plan review, finding 1).
- Lanes over the draft: no `LANES-NEW` line; every `CLASH` the draft prints the current file prints already.
- `backlog_moves.sh unplaced` over the draft and the frozen set: #346 alone.

## The draft's changes

The draft is `planning/backlog.md` at 33f396ea with these edits (applied by a scratch script; the build reapplies them by hand or by the same text):

1. A new `**Verified:** 2026-12-16 against 56 open issues` paragraph before "How to use this file", naming #339, #344, #345, the premises above, the merges since the last pass, the research check, the other repos' work in words, and ending `· #346`.
2. Moves row 42: batches `48, 57: ..., the discharge file's header (3 issues)`. Row 44: batches `51, 52, 53, 56: station sources on the blended build, the UTC-7 day stamps and all-zero provisional records, the joined gauges in the departure scripts, the lake flag on a refused snap (7 issues)`.
3. Order row 52: `the UTC-7 stations' day stamps and all-zero records in the readers: #317, #319, #339 | 3 |`, gate the owner's (#339's drop, flag or document), headless `—`. Order row 53: "after batches 52 and 56". New Order rows 56 (#341, #345, the owner's gate, headless `—`) and 57 (#308, #344, gate `—`, headless `likely`).
4. Section 52 retitled, #339's paragraph added, Touches gain `man/wet_station_daily.Rd` and `tests/testthat/test-wet_station_daily.R`, gate rewritten. Section 53: "batches 52 and 56, whose `R/` edits rekey the donor test's cache".
5. New sections `### 56. The lake flag on a refused snap` (carried by move 44, #341) and `### 57. The discharge file's header` (carried by move 42, #308), before `## Singles`.

The script that made the draft from `planning/backlog.md` at 33f396ea (`python3 <script> <copy of the file>`; it refuses if any old text is not found exactly once, so on a moved file it names the edit to redo by hand):

```python
import sys

path = sys.argv[1]
s = open(path).read()


def rep(old, new):
    global s
    n = s.count(old)
    if n != 1:
        sys.exit(f"expected one match, found {n}: {old[:80]!r}")
    s = s.replace(old, new)


VERIFIED = """**Verified:** 2026-12-16 against 56 open issues · **Produced by:** a read of every open issue the file did not place
(#339, #344 and #345, filed since the last pass's report) and their comments · each premise read against the tree at
33f396ea (#339: `wet_provisional_daily()` in `R/wet_station_daily.R` returns every provisional day as read, an all-zero
record included; #344: the `**Issues:**` list in the header of `research/discharge_publish.md` names no #274, while its "A dataset
with no time column" paragraph cites it; #345: `wet_snap_lake()` in `R/wet_station_snap.R` computes `lake` on every picked
candidate without reading `accepted`, which `wet_snap_pick()` has already set, so a refused snap carries a flag computed for
another stream; wet's analyses read `lake` only on accepted snaps, and the snap-sweep diagnostic prints it for every
station) · since the last pass, move 34 merged (PR #338) and the last pass's own pull request (PR
#343); move 37's pull request (PR #340) and #325's (PR #337) are open, and moves 24 and 37 are claimed · on #325's branch `R/wet_station_daily.R` is one of the files its inputs cache
is keyed on, so once PR #337 merges any edit batch 52 makes to it stales #325's three reports and the cache move 45 reads:
move 44 now waits on PR #337 too · the research check
(the same seven files flagged as the last pass found, each settled by an earlier pass; `runoff_prior_art.md`, by age, is
#265's in batch 46) · open issues and pull requests across the organisation on the provisional discharge archive and the
station snap: the water temperature archive's repository has no open work on its discharge parameter; knowledge's low-flow
work in life-stage windows reads `wet_station_snap()`'s `lake` (setting it to `NA` where a snap is refused) and
`wet_station_daily()`, so batch 56's choice and #339's reach it, and either leaves its workaround harmless · #346

"""
rep("How to use this file: `/backlog-sweep` writes it.", VERIFIED + "How to use this file: `/backlog-sweep` writes it.")

# Moves rows
rep("| - [ ] 42 | #308 | 48: the shared point said in the catchment lib, the two trees' points compared, the catchment reader timed (2 issues) |",
    "| - [ ] 42 | #308 | 48, 57: the shared point said in the catchment lib, the two trees' points compared, the catchment reader timed, the discharge file's header (3 issues) |")
rep("| - [ ] 44 | #341 | 51, 52, 53: station sources on the blended build, the UTC-7 day stamps, the joined gauges in the departure scripts (5 issues) | open |",
    "| - [ ] 44 | #341 | 51, 52, 53, 56: station sources on the blended build, the UTC-7 day stamps and all-zero provisional records, the joined gauges in the departure scripts, the lake flag on a refused snap (7 issues) | **waiting** on PR #337 |")

# Order rows
rep("| 52 | #341 | the UTC-7 stations' day stamps in the readers: #317, #319 | 2 | — | likely | both came from move 43's re-read and need one read of the archive's stamps by station; their edits under `R/` land before batch 53's donor rerun, whose cache is keyed on every file there |",
    "| 52 | #341 | the UTC-7 stations' day stamps and all-zero records in the readers: #317, #319, #339 | 3 | the owner's: an all-zero provisional record dropped, flagged in `status` or documented, since each changes or explains what `wet_station_daily()` returns; and whether #325's input chain reruns on the archive as it then stands or keeps its reports as its record | — | #319 and #339 need one read of the archive's provisional records by station, and #317 is a help fix from the same re-read; they follow PR #337's merge, whose input cache is keyed on `R/wet_station_daily.R`; their edits under `R/` land before batch 53's donor rerun, whose cache is keyed on every file there |")
rep("| 53 | #341 | the joined gauges in the departure scripts: #316 | 1 | the owner's: provincial days admitted by a dated amendment to the site script's registered rule (\"HYDAT approved days only\") and to the donor rule, each day counted once | — | reads the join batch 51 checks, and rebuilds the donor test's cache once, after batch 52 |",
    "| 53 | #341 | the joined gauges in the departure scripts: #316 | 1 | the owner's: provincial days admitted by a dated amendment to the site script's registered rule (\"HYDAT approved days only\") and to the donor rule, each day counted once | — | reads the join batch 51 checks, and rebuilds the donor test's cache once, after batches 52 and 56 |")
ROW55_END = "scored on batch 54's holdout by the same new scripts |\n"
rep(ROW55_END, ROW55_END
    + "| 56 | #341 | the lake flag on a refused snap: #345 | 1 | the owner's: `lake` set to `NA` where `accepted` is `FALSE`, or the help saying it describes the snapped candidate, since a caller outside wet reads it | — | an edit under `R/` that moves no wet output, landing before batch 53's donor rerun so its cache is built once |\n"
    + "| 57 | #308 | the discharge file's header: #344 | 1 | — | likely | a one-line edit to a research file on the catchment tree, whose Postgres load the line cites, in the move that writes up the catchment tree's reader |\n")

# Batch 52 section
rep("""### 52. The UTC-7 stations' day stamps in the readers
""", """### 52. The UTC-7 stations' day stamps and all-zero records in the readers
""")
rep("""`R/wet_bcenv_daily.R`'s header gives UTC-7 for the provincial files
as the Peace and Liard drainages, and the plan reads it against the same table.
""", """`R/wet_bcenv_daily.R`'s header gives UTC-7 for the provincial files
as the Peace and Liard drainages, and the plan reads it against the same table. #339 joins them: `wet_station_daily()`
returns 08MG022's provisional discharge (Harrison River below Morris Creek, no HYDAT discharge) as 0 on every one of its
1,400 days, most likely a level-only gauge. The same read of the archive's provisional discharge by station counts the
stations whose every day is 0, and the reader drops them, flags them in `status` or documents the case. #325's inputs
script drops such a record itself; the plan says whether that filter stays once #325's pull request (PR #337) has merged.
#339 was filed by #325's work, which no move carries. On #325's branch `R/wet_station_daily.R` is one of the files
`scripts/temp_flow_lib.R` keys its inputs cache on, so once PR #337 merges, any edit this batch makes to the reader (the
comment fix included) stales `data/checks/temp_flow_inputs_20260717.txt`, `data/checks/temp_flow_recover.txt`,
`data/checks/temp_flow_20260717.txt` and the cache move 45 reads: this batch follows that merge (move 44 waits on PR
#337), and its plan reruns #325's chain or leaves those reports as #325's record. If #339 is documented or flagged, the
text also goes where wet describes the provisional source (`CLAUDE.md`'s "Station flow after HYDAT",
`research/station_flow_departure.md`).
""")
rep("""**Touches:** `R/wet_temp_daily.R`, `man/wet_temp_daily.Rd`, `R/wet_station_daily.R`, and a new `scripts/station_day_stamps.R`""",
    """**Touches:** `R/wet_temp_daily.R`, `man/wet_temp_daily.Rd`, `R/wet_station_daily.R`, `man/wet_station_daily.Rd`, `tests/testthat/test-wet_station_daily.R`, `CLAUDE.md`, `research/station_flow_departure.md`, `scripts/temp_flow_inputs.R`, `scripts/temp_flow_lib.R`, `data/checks/temp_flow_inputs_20260717.txt`, `data/checks/temp_flow_recover.txt`, `data/checks/temp_flow_20260717.txt` (each of the last eight only where the gate's choices reach it), and a new `scripts/station_day_stamps.R`""")
rep("""Gate: none for the owner, unless the label check finds days labelled a day off: the fix, which changes what
`wet_station_daily()` returns at those stations, then goes to the owner.""",
    """Gate: #339's choice is the owner's (drop, flag or document an all-zero provisional record), since each changes or
explains what `wet_station_daily()` returns; whether #325's input chain reruns on the archive as it then stands or its
reports stay as #325's record; and, if the label check finds days labelled a day off, the fix, which
changes what it returns at those stations, goes to the owner too.""")

# Batch 53 text
rep("and batch 52, whose `R/` edits rekey the donor test's cache.",
    "and batches 52 and 56, whose `R/` edits rekey the donor test's cache.")

# New sections before Singles
NEW = """### 56. The lake flag on a refused snap

- [ ] Carried by move 44, #341

#345: `wet_station_snap()` returns `lake` for a station whose snap it refused (`accepted = FALSE`), computed against the
refused candidate's upstream area, not the gauge's, so it can be `TRUE` or `FALSE` for a stream the gauge is not on
(08KD001 `TRUE`, 08EC014 `FALSE` in knowledge's low-flow run, which now sets it to `NA` where a snap is refused). wet's
analyses read `lake` only on accepted snaps (the snap-sweep diagnostic prints it for every station, and its tracked report
lists only an accepted one), so no wet output moves. The edit is under `R/`, so it lands before batch 53
reruns the donor test, whose cache is keyed on every file there, as batch 52's do.

**Touches:** `R/wet_station_snap.R`, `man/wet_station_snap.Rd`, `tests/testthat/test-wet_station_snap.R`

Gate (the owner's): `lake = NA` where `accepted` is `FALSE`, or `?wet_station_snap` saying `lake` describes the snapped
candidate and means something only where `accepted`; a caller outside wet reads it.

### 57. The discharge file's header

- [ ] Carried by move 42, #308

#344: the `**Issues:**` list in the header of `research/discharge_publish.md` names no #274, though its "A dataset with no
time column" paragraph (the catchment traits loaded into Postgres) cites it. The plan adds it in order, between #266 and
#279, and touches nothing else. Found in the review of move 34's merge, so it joins a move other than that one: move
42, which writes up the catchment tree's reader.

**Touches:** `research/discharge_publish.md`

Gate: none for the owner.

## Singles
"""
rep("## Singles\n", NEW)

open(path, "w").write(s)
print("ok")
```

## The go (2026-12-17)

Step 5's re-list at the go read 53 open issues against the 56 frozen: `GO-CLOSED` #276, #294 and #312, closed by move 37's pull request (PR #340), which merged after the report; no `GO-NEW`; no `GO-MERGED` (PR #337 still open, so moves 44 and 45 stay waiting). Applied as facts: the three go to `## Closed and transferred` as "closed since the report", the `**Verified:**` paragraph says the re-list and that move 37 merged after the report (main had already ticked move 37 and batches 44 and 50). The draft script above applied cleanly to the file as merged from main (its only change since 33f396ea was move 37's tick). Coverage: all 56 frozen placed (#346 exempt). Scan clean on the file and both drafts; #341 and #308 edited, each live body equal to its draft; `members_check.sh --list` reads #339 under 52, #345 under 56, #344 under 57; tick on a copy clean; lanes print the same 18 `CLASH` lines as the file before the pass; model read clean. Claims at the go: moves 24 and 38 (#240, #295 `in-flight`), written into the `**Verified:**` line after review round 1.

Review round 2 (2026-12-17): batch 52's Touches names seven conditional files after the test file, so "the last eight" (in the draft script above and the report) reads "the last seven" in the file and in #341's body; and two organisation-search statements carried from the park were re-read at the go: knowledge's low-flow pull request merged at 03:42 UTC on 2026-12-17 (now "merged ... after the report"), and the water temperature archive's repository holds one open issue on its discharge parameter (stored provisional values replaced after archiving, filed 2026-11-28), none on all-zero records or day stamps, which the park's "no open work on its discharge parameter" missed. The research check re-run at the go flags the same seven files.

Review round 3 (2026-12-17): knowledge's merged low-flow script reads `wet_station_daily()` for HYDAT days only, so #339's choice does not reach it; the clause round 2 reworded kept that claim, so it is cut to what holds (the `lake` read; batch 56's choice reaches it). The #325 single now says moves 44 and 45 wait on PR #337, as the Moves table does.

Review round 4 (2026-12-17), an enumeration of 70 sentences and fact copies, three defects: `scripts/station_snap_sweep.R` compares `lake` at every station but prints it only where a snap changed, so the parenthetical on the diagnostic (found short a second time, after the Plan review's rewording) is cut, in the `**Verified:**` paragraph, section 56 and #341's batch 56, leaving "wet's analyses read `lake` only on accepted snaps"; Order row 57's cell named the discharge file as "a research file on the catchment tree", now "the discharge research file's header"; and batch 52's conditional Touches gain `research/station_temperature_fill.md`, which quotes the three `temp_flow` reports' numbers on #325's branch ("the last eight" again, in the file and #341). That file adds one `CLASH`, moves 23 and 44, already ordered: move 23 waits on move 45, which waits on move 44; no row changes. Lanes now print 19 `CLASH` lines.
