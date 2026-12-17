# Review round 5 (#346): enumeration over round 4's fixes and every copy of the facts they changed

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: by heading; the diff edits no R code and the probes ran one throwaway R script over bundled `.rds` files (no heading's tool or shape applies to the diff); 0 read.
- `code-check-shell.md`: by heading; read "`gh` CLI" and "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" (the probes use `gh api`); the rest not read.
- `code-check-spatial.md`: by heading; no heading applies (no spatial code); 0 read.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped).
- Index, diff and changed files read from file.

## Enumeration

Built by construction, measured 2026-12-17 against HEAD ed644f2a (origin/main unmoved since 2070300; PR #337's head 18474e5d fetched to a remote-tracking ref), the live #341 (updated 07:42:49Z) and #308 (07:17:22Z) bodies, and `backlog_moves.sh list / lanes / prwaits / unplaced` run read-only on the file in place. 123 items.

### (A) Round 4's 70 items

`git diff 84424b9d HEAD` touches `planning/backlog.md` at four places only (the `**Verified:**` paragraph's #345 clause, batches row 57's last cell, section 52's Touches, section 56's #345 paragraph; the cut at old line 189 shifts every later line number down by one), appends one paragraph to `findings.md` and adds `review-round4.md`; #341's body changed in batch 52's Touches and batch 56's "Why here"; #308's body was not edited after round 4 began.

- Moved by the fixes, re-measured: 7, 33, 53 (the snap-sweep clause, now cut: TRUE, see B1, B4, B6); 19 (row 57: TRUE, B2); 28, 50 (Touches count and completeness: TRUE, B3, B5); 67 (lanes count: now 19, restated in `findings.md`'s round 4 note, TRUE, C4).
- Time-dependent, re-measured: 1 (53 open issues now, the same 53); 8, 9 (PR #337 still OPEN at 18474e5d; #240 and #295 open, labelled `in-flight`); 15, 42, 59, 60 (`prwaits` prints moves 44 and 45 on PR #337); 64 (`unplaced` over the 53 open issues prints only #346, exempt; #339, #344, #345 each in one batches row).
- The other 55 items (2-6, 10-14, 16-18, 20-27, 29-32, 34-41, 43-49, 51-52, 54-58, 61-63, 65-66, 68-70): their text lies outside every hunk above and outside both edited passages of #341; their sources (the tree at 84424b9d, which differs from HEAD only in `planning/`; closed issues and merged PRs) cannot have moved. Untouched; round 4's verdicts stand.

### (B) Every sentence round 4's fixes wrote or changed (21)

1. `backlog.md:189` "...a refused snap carries a flag computed for another stream; wet's analyses read `lake` only on accepted snaps)": TRUE (`scripts/wb_stations.R` sums `acc$lake`; `scripts/wb_cv_lib.R:236`, `wb_validate.R`, `wb_shape_daily.R`, `wb_share_donor.R`, `runoff_products_compare.R` read `cal$lake`, calibration gauges only; `temp_baseline_traits.R` keeps accepted rows; the only bundled frame holding `lake`, `inst/vignette-data/monthly_values.rds$gauges`, is calibration gauges). The paragraph's parentheses still balance.
2. Row 57 "a one-line edit": TRUE (`research/discharge_publish.md` line 3 holds the whole `**Issues:**` list).
3. Row 57 "to the discharge research file's header": TRUE (title "Published discharge: where it lives and how it is named"; line 3 is the header).
4. Row 57 "adding the issue that loaded the catchment tree into Postgres": TRUE (#274, "wet_db_load() for the catchment traits, a dataset with no time column", closed 2026-12-16; NEWS line 11).
5. Row 57 "in the move that writes up the catchment tree's reader": TRUE (move 42, batch 48 "the catchment reader timed"; section 57 and #308 say the same). Row still 7 cells; all 102 table rows 7 cells, as both headers.
6. Section 52 Touches gains `research/station_temperature_fill.md`: TRUE (on PR #337's branch its discharge section quotes `temp_flow_20260717.txt`'s 133 stations, 0.7, 5.4, 780 station-years, 59 years, the table's MAEs; `temp_flow_recover.txt`'s 30 stations and 23.0; 889 truth years, in the inputs report and the main report).
7. "(each of the last eight ...)": TRUE, eight files follow the test file (`CLAUDE.md`, the research file on departures, two `temp_flow` scripts, three reports, the fill research file).
8. "the research file quotes the three reports' numbers on #325's branch": TRUE (6).
9. The Touches is complete for the gate's rerun option: the reports, their scripts, and every file quoting them that PR #337 adds (`git grep temp_flow` over PR #337's research, `CLAUDE.md`, README, vignettes, NEWS and backlog finds only the fill file and `CLAUDE.md`, both in the Touches).
10. Section 56 "wet's analyses read `lake` only on accepted snaps, so no wet output moves": TRUE (as 1; `scripts/station_snap_sweep.R:281-287` compares and prints only changed stations, an `NA` on both sides counts as unchanged, so its tracked report does not move).
11. Section 56's paragraph still reads whole ("...as batch 52's do": batch 52 edits `R/wet_temp_daily.R` and `R/wet_station_daily.R`): TRUE.
12. #341 batch 52 Touches: identical file list to section 52, "(the last eight only where the gate's choices reach them; ...)": TRUE, matches.
13. #341 batch 52 "quotes the three reports' numbers": TRUE (6).
14. #341 batch 56 "Why here": the clause is cut, "...so no wet output moves; a caller outside wet reads it": TRUE, matches section 56 and the gate.
15. `findings.md:229` "an enumeration of 70 sentences and fact copies, three defects": TRUE (`review-round4.md`).
16. "`scripts/station_snap_sweep.R` compares `lake` at every station but prints it only where a snap changed": TRUE (lines 281-287, 350-353, 408-410; it also prints the count of stations whose `lake` changed, which is no per-station print).
17. "cut, in the `**Verified:**` paragraph, section 56 and #341's batch 56": TRUE, all three.
18. "Order row 57's cell ... now 'the discharge research file's header'": TRUE. (The row is in the batches table; "Order" names the section heading the table sits under.)
19. "batch 52's conditional Touches gain `research/station_temperature_fill.md` ... ('the last eight' again, in the file and #341)": TRUE.
20. "That file adds one `CLASH`, moves 23 and 44, already ordered: move 23 waits on move 45, which waits on move 44; no row changes": TRUE (`lanes` prints `CLASH 23 44: research/station_temperature_fill.md`; `list`: 23 waits on 20, 31, 37, 38, 45; 45 waits on 34, 37, 38, 40, 41, 42, 44). The same file also joins the existing `38 44` and `44 45` lines, which adds no line.
21. "Lanes now print 19 `CLASH` lines": TRUE (19).

### (C) Every other place stating a fact round 4 changed (32)

What prints or reads `lake`:
1. #341 "If we do it" (`lake` on a refused snap `NA` or documented): TRUE, unchanged.
2. Section 56 gate and #341 batch 56 gate ("a caller outside wet reads it"): TRUE.
3. `task_plan.md:33, :74`, `findings.md:120, :191`, `review-plan.md:14` still carry the cut clause: the park's record (excluded by convention); `findings.md:229` records the correction.

Batch 52's Touches and its count:
4. Section 52 and #341 batch 52: TRUE (B6-B13).
5. Batches row 52 names no files, only the cache key on `R/wet_station_daily.R` and the donor rerun: TRUE, unaffected.
6. `findings.md:171` (draft script) and `:225` (round 2's "the last seven"): records, superseded by `:229`.
7. Moves row 44 lists no files: unaffected.

Which file batch 57 edits:
8. Section 57: `research/discharge_publish.md`, between #266 and #279: TRUE.
9. #308 batch 57 "Why here" and Touches: TRUE, matches.
10. #308 order line (batches 48, 57; waits 33, 34, 37-41): TRUE, matches `list`.
11. `task_plan.md:16` ("move 42 already writes up the catchment tree, whose Postgres load (#274) the line cites"): TRUE.
12. `findings.md:148` (draft script's old row 57 wording): record, superseded by `:229`.

The `CLASH` lines and the waits that order them (`lanes` output, 19 lines; each pair ordered by `waits on` directly or through a chain):
13-31. `23 38` (23 waits 38), `23 44` (23→45→44), `23 45` (23 waits 45), `25 40` (25 waits 40), `38 40`, `38 41`, `38 42`, `38 44`, `38 45` (each later move waits 38), `40 41`, `40 42`, `40 44`, `40 45` (each waits 40), `41 42`, `41 44`, `41 45` (each waits 41), `42 44`, `42 45` (each waits 42), `44 45` (45 waits 44): all ordered, no row change needed.
32. `task_plan.md:127`, the Validation proof "`lanes` prints no `CLASH` the report did not name", and `task_plan.md:52` (the report: "every `CLASH` it lists the current file already prints", the added files "touched by no other open move"): the report line is the park's record (excluded), but the Validation line is the live acceptance test for the unticked "Tests pass" box, and it now fails on `CLASH 23 44` (and on the fill file joining `38 44` and `44 45`); see the finding.

Leak scan: the lines added since 84424b9d and the two edited #341 passages name no host, port, local path, env file, private repository or client.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:127 (Validation, "How each change is proved") — the proof for the unticked "Tests pass" box says "`lanes` prints no `CLASH` the report did not name". Since round 4 added `research/station_temperature_fill.md` to batch 52, `lanes` prints `CLASH 23 44: research/station_temperature_fill.md`, which the report (task_plan.md:50-52, which also says the files the pass adds to move 44 are "touched by no other open move") does not name, and the fill file now also sits in `38 44` and `44 45`. The clash is harmless (23 waits on 45, which waits on 44) and `findings.md:229` records it, but the acceptance line as written fails, and a box ticked against it, or a PR body or archive README written from the report and `progress.md:72` ("checks clean (... lanes ...)"), would state that the pass added no clash. The criterion needs the exception written beside it (or the archive README and PR body need to say the review added one ordered clash), so the record and the tool agree.
  - **Rule:** `code-check.md`, "Written data outlives the fix" (when a derived value changes, enumerate every artifact quoting it).

Everything else in the set holds: round 4's three fixes are correct in all three places each, and they introduced no new false claim, malformed row, misplaced issue or leak.
