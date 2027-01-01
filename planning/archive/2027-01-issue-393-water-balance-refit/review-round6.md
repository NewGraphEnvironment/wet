# Review of round 5's fixes, round 6

Range: d60c5b11..b7514da6.

## Checklist read

- `code-check.md`: the prose of all 14 headings under "Mechanisms"; "Documentation Staleness". The other 24 headings not read beyond the index.
- `code-check-r.md`: "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", both in full. The other 142 not read beyond the index.
- `code-check-spatial.md` (103), `code-check-shell.md` (81), `code-check-python.md` (11): index only. No spatial, shell or Python code changed.
- index, diff and changed files read from file.

## Claims by evidence

Reports are under `data/checks/`.

| file:line | claim | source | verdict |
|---|---|---|---|
| CLAUDE.md:25 | the temperature baseline's frame holds the old places until `scripts/temp_baseline_traits.R` rebuilds it (#424) | the script writes the frame; #424's body | holds |
| CLAUDE.md:25 | it can on a stations file made since #393 and refuses on an older one | `scripts/temp_baseline_traits.R:115-129`: the stop compares its own snaps with `wb_stations_path(release)` and never reads the frame; agrees with CLAUDE.md:153 and `research/station_snap.md:22` | holds (read, not run) |
| CLAUDE.md:144 | flow departure, station, scenario and water temperature stay on July's record by the owner's word of 2026-12-29 | `planning/active/task_plan.md:45` | holds |
| CLAUDE.md:144 | the channel-scale pilot with them | `planning/active/review-plan.md`, item 16; not credited to the owner | holds |
| CLAUDE.md:144 | run them with `WET_HYDAT_RELEASE=20260717` | every `release` test in those scripts wants 20260717 or takes what it is given; none but `scripts/departure_pcic.R` compares it with `wb_shipped_release`; the July reports the pilot, the scenario scripts and `scripts/channel_temp_compare.R` read exist | holds |
| CLAUDE.md:144 | `scripts/departure_pcic.R` cannot run that way | line 295 stops on any release but 20260717; line 327 calls `shipped_heldout()`, `scripts/pcic_routed_lib.R:97` wants `wb_shipped_release`, now 20261019 | holds |
| CLAUDE.md:144 | it runs only at tag `fit-20260717-published`, the commit before the refit's first change | the tag is 740a8a79, whose `wb_shipped_release` is 20260717 | holds (both stops pass there; not run) |
| CLAUDE.md:144 | `scripts/pcic_coverage.R` moves to the new build with #423, its report July's until then | #423 phase 5; `pcic_coverage_20260717.txt` names live build 79ce4296 | holds |
| CLAUDE.md:152 | until the move is made the new run, its two fits and both remade stations files are only in the branch's worktrees, `042b51cc4a` at the top of the main checkout's `data/wb/` | given as measured; this worktree holds the run, both fits and both files; the move is the open box at `task_plan.md:143` | holds |
| CLAUDE.md:152 | #370 is how a run was lost | CLAUDE.md, "Gitignored" | holds |
| CLAUDE.md:152 | neither run has its segment tables there; #393 built its own on another machine, in its worktree | this worktree's `fit_20261019/` holds `segment/` and `segment_daily/`; the other machine's side as given | holds |
| research/discharge_publish.md:87 | `cfu` decided again on 2026-07-17 (#81) and 2026-10-19 (#393) | #81's archive README; `wb_aet_compare_20261019.txt:43-44` ("WINNER: cfu", "SHIPS: cfu") | holds |
| research/monthly_error.md:3 | inputs are July's fit, the shipped one until #393 | `wb_fit_lib.R`; `gauge_monthly_compare_20260717.txt`, `wb_small_basin_20260717.txt` name run 042b51cc4a; agrees with its line 5 | holds |
| research/wally.md:3 | the same | `wally_compare_20260717.txt` names run 042b51cc4a | holds |
| research/water_balance_method.md:13 | the lookup-area and station regulation reports read the tables published from July's fit | `segment_lut_area.txt:4`, `station_regulation_20261028.txt:37`: parts digest `1ae9e657...`, the live July build's | holds |
| research/water_balance_method.md:13 | the depth report and the network join read them too | `segment_depth_20260717.txt` (that digest), `discharge_network_join_20260717.txt:7` (79ce4296) | holds |
| research/water_balance_method.md:13 | the list, as the reports that stand on July's fit or the one before blending | a search of every report for the two runs and July's build | does not hold: incomplete (finding 1) |
| research/water_balance_method.md:382 | `fwa_indexpoint()` returns one segment within a stream, and broke a tie by row order until fwapg#41's migration, which takes the segment starting at the shared vertex | NewGraphEnvironment/fwapg#39's body; `research/station_snap.md:39` | holds |
| research/water_balance_method.md:382 | the database wet snaps on has had it since 2026-12-29 | `findings.md`, "The database change" (19:41 UTC that day) | holds |
| research/water_balance_method.md:382 | 08KD006's snap moves, 08EC013's does not | `research/station_snap.md:31,39`; agrees with line 394 | holds |
| tests/testthat/test-wet_station_daily.R:454-459 | after a refresh the archive can hold yesterday already, so the feed has no day to add and none may come back | `R/wet_station_daily.R:183-190`; the archive read on 2027-01-01 ends 2027-01-01 | holds |
| planning/active/findings.md:322 | the list is a table of 79 rows, each with its source | counted: 79 | holds |
| planning/active/findings.md:324 | `scripts/departure_pcic.R` runs under no release setting; the mend is in the split issue | as above; #423, "Found while building #393" | holds |
| planning/active/findings.md:325 | the archive holds 2027-01-01; the test's probe asked for a range ending before it starts; the reader returns nothing; the test now skips | the archive read; the live test run alone: 0 failed, 1 skipped with that message | holds |
| planning/active/findings.md:325 | the suite: four parts, 1,100 tests, one error, 17:49 UTC | no log of it found | not verified |
| planning/active/findings.md:326 | the reader leaves today out of the feed but takes it from the archive | `R/wet_station_daily.R:181` (`Sys.Date() - 1`); `wet_provisional_daily()` cuts no date | holds |
| planning/active/progress.md:59 | 138 of 943,950 pixels differ | the two PNGs compared exactly: 138 | holds |
| planning/active/progress.md:60 | what was next when written | lines 59, 62 | holds |
| planning/active/progress.md:65 | 79 claims, 73 hold, no wrong number in section 0, `NEWS.md` or the new section | `review-round5.md` | holds |
| planning/active/progress.md:65 | the six that did not hold are fixed | finding 1 below | does not hold for one in part |

30 rows: 27 hold, 2 do not (one cause), 1 not verified.

### `shipped_heldout()` and the release

Called by `scripts/pcic_routed_compare.R:36`, `scripts/gauge_monthly_compare.R:119`, `scripts/departure_pcic.R:327`, `data-raw/monthly_vignette_data.R:73` and `data-raw/segment_vignette_data.R:61`. Of the families CLAUDE.md:144 names, only `scripts/departure_pcic.R` is among them, and it is the only one the release setting itself shuts out. `scripts/station_snap_sweep.R` also cannot run now, for another reason: it refuses a database that has the tie-break, whatever the release, as CLAUDE.md:24 says.

### The test's guard

- The condition is the reader's. The reader has `start = max(Sys.Date() - 540, last day held + 1)`, `end = min(to, Sys.Date() - 1)` with `to` infinite here, and returns nothing when `start > end`; the test has the same `start` and `start > Sys.Date() - 1`.
- A reader that returned real-time days there still fails the test: `expect_false()` runs before the `skip()`, and a failed expectation followed by a skip is counted as a failure (tried on a stand-in: failed 1, skipped TRUE).
- When the feed has a day to give, `start` is at most yesterday, the guard is not entered, and the failing branch for "the feed holds days and none came back" is reached as before.

## Round 5's findings

1. CLAUDE.md:144: answered. The owner's four families are the recorded ones, the pilot is credited apart, and `scripts/departure_pcic.R` and `scripts/pcic_coverage.R` are each described as the code has them.
2. CLAUDE.md:25: answered.
3. CLAUDE.md:152: answered; what is owed is said first, with the warning, and the segment tables are right for both runs.
4. The four unchanged sentences: answered, all four; no new contradiction with `research/station_snap.md` or line 394.
5. The two ticked boxes: the first answered (`findings.md:322` points to the list); the second in part. The two reports round 5 named are in, others of the same kind are not (finding 1).
6. `progress.md`: answered.

## Findings

- **[severity: fragile]** research/water_balance_method.md:13 — the list of reports that stand on a fit before the shipped one is still incomplete, and it reads as complete ("On the 2026-07-17 fit ...: ..."). The fix added the two reports round 5 gave, not the rest of the set. Also not rerun, standing on July's fit or its published tables, and unnamed: both Gosnell site reports (`departure_site_gosnell_bulk_20260717.txt:193`, `departure_site_gosnell_morr_20260717.txt:193`: the normal is the published daily table, digest `1ae9e657...`), `station_snap_compare_20260717.txt:3` (published flow, the same digest), `temp_flow_inputs_20260717.txt:5` (fit run 042b51cc4a) and `temp_trait_candidates.txt:6` (the same digest). On run 768876badf and unnamed: `geoglows_crosswalk_20260717.txt:4` (the gauges' areas). A session using the list to tell which reports are current takes these six for reports on the shipped fit; of them #423 lists the Gosnell two and the crosswalk. `task_plan.md:129` asks for each such report and is ticked, and `progress.md:65` says the six claims are fixed. Name them, or say that the list holds only the reports this section draws on.
  - **Rule:** `code-check.md`, "Documentation Staleness"

No other claim in the range was found wrong, and no fix contradicts another copy of its fact in `CLAUDE.md`, `research/` or `README.md`.

Private matter: the added lines of the whole range, `review-round5.md` included, were searched for home paths, host names, ssh commands, ports and private repository names; none found.

## Limits

- Of the tests, the live Buck Creek test alone was run, and it took the new guard's branch: the branches after it were read, not seen to run today. No script, database query or BUILD was run; the release stops are read from the code.
- That `scripts/departure_pcic.R` runs at the tag rests on its two release tests passing there; the fit, the database and the yearly files it also needs were not tried.
- Where the runs lie on the other machine is as given, not listed.
- The suite's counts (1,100 tests, one error) have no log here to read.
