# Code check, round 1: branch 365-backlog-sweep-2026-12-21 against origin/main (a121b47c)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, and "Documentation Staleness"; 24 other headings not read.
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's", "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", "FWA `upstream_route_measure` misses the next segment's start"; 97 not read.
- code-check-shell.md: "`gh` CLI", its first part (76 not read).
- code-check-r.md: no heading matches the diff, which holds no R code; 136 not read beyond the index.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:1448 (and batch 60's Touches line, 1451) — batch 60 tells its session that "`CLAUDE.md`'s rule on side channels' lookup area gains the main-flow case". That rule (`CLAUDE.md`:2084, "FWA lookup area follows watershed codes, so side channels get the river's") sits below the `DO NOT EDIT BELOW THIS LINE` marker at `CLAUDE.md`:180. The block is generated, and above the marker the lookup is only described in passing (lines 52 and 59), not stated as a rule. A session that follows the batch edits generated text, and the next conventions sync removes the edit, so the main-flow case is lost with the batch ticked as done. Fix: say the case goes above the marker (beside the catchment traits or `scripts/segment_output.R` text), or into the shared convention at its source.
  - **Rule:** none
- **[severity: fragile]** planning/backlog.md:1336-1339 (repeated in the body of #341, batch 56) — the measurement is to run "over every station a caller snaps", but the list that follows is wrong in both directions.
  - It includes "the logger pool", which `wet_station_snap()` does not place. `scripts/temp_loggers.R` (lines 36-37, 79-84) uses `rg_sql_snap` and `rg_snap_pick()`, the regulation rule's own copy of the picker, and loggers carry no drainage area. No logger site can move with the snap.
  - It leaves out `scripts/channel_scale_pilot.R`:510, which does call `wet_station_snap()`, for its site gauges missing from the stations file.
  - The next sentence names only the station regulation table as a reader of the picker's copy; the logger placement is a second one.
  - Why it matters: the session looks for moves in a pool that cannot move and reports "every caller" with one unmeasured.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:1417-1418 (repeated in the body of #366, batch 59) — "if this move lands after move 44's donor rerun, that cache is built again" contradicts the order the same pass sets: move 44's row now waits on 47, and batches 56 and 60 say so, so move 47 always lands first. The sentence dates from before that wait was added. A planner reading batch 59 alone takes the order as open and plans for a rebuild that cannot happen. Fix: say move 47 lands before move 44, so the donor cache is built once.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/backlog.md:315 against the body of #342 — the pass adds 47 to move 45's `waits on`, and #366 says moves 44 and 45 wait on it, but only #341's `Order:` line was edited. #342's still lists "moves 34, 37, 38, 40, 41, 42, 44 and 46". `/planning-init #342` reads that body as the move's spec, and it does not say that batch 60 can change the baseline's frame, which is why the wait exists. The wait does hold through move 44 and in the table, so the risk is a plan that misses the frame change, not an early start. Fix: add move 47 and its reason to #342's `Order:` line.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and found right

- #364's measurement, rerun read-only on the local fwapg: the five segments read 1,103.4 km² through polygon 7653647 (local code 400.431358.758376), their neighbours below 1,050.5 to 1,056.4, and the five named candidates 886.0.
- #361's counts, rerun on the stations file: 5 of 336 accepted calibration stations and 3 of 117 accepted test stations off their own line, the same eight the issue names. The flows and distances match `data/checks/temp_baseline_own_line.txt`.
- #363: the three internals, the one export, and the two code lists are as stated. The discharge upload's guard does compare all of `R/` with the build commit; the build's own guard excludes `R/wet_catalog.R`.
- Every backticked path exists, except the two introduced as new.
- `list`, `lanes`, `free`, `prwaits`, and `tick` on copies parse and tick cleanly. `unplaced` over the open issues prints only #365.
- #366's and #364's bodies agree with the file apart from the point above. The fwapg network check is closed as stated.
- No private host, credential or client detail in the diff, and the other repositories batches 56, 59 and 60 name are public.
