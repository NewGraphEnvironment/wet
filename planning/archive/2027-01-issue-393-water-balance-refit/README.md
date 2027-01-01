# Backlog move 53: the next refit of the water balance (#393)

## Outcome

The water balance is refitted on HYDAT 2026-10-19, and the balance's flow tables are built from it, held for the owner's upload. The fit takes three changes held for it: a calibration gauge on a segment whose polygon is measured further down its river takes its observed depth over the main-flow tree's area at the gauge (#389, 12 of 315 gauges); the snap the fork's tie-break settles (#76, 08KD006) with the places #361 moved; and the zone-share wording in the files the scores hash (#334). The new release passes the acceptance rule already written and ships. Flow hardly moves, so what the upload carries is the record the tables name, not a change a reader would see.

What was learned: a new HYDAT release can change no score at all. This one holds the same daily flows in 1981–2010 at every gauge the balance uses, so the whole difference from the published fit is the gauges' area. A guard that shows a thing agrees with itself is not one that shows it is the thing meant: that was behind all three rounds on the new code, and each time the mend was a second record made elsewhere. And on a machine short of memory, a long job's workers are set by the free memory, not by the processors.

What stands now is in `research/water_balance_method.md` (section 0 and "Accepting the next refit"), `research/discharge_publish.md` ("Built on HYDAT 2026-10-19, not yet live") and `research/station_snap.md`.

## Measurement

- **Run parity:** run `47d09f623f`, 15 min 30 s on 4 workers; 277 of 277 files byte-identical to `042b51cc4a` (`scripts/wb_run_compare.R`). The key moved for wording alone.
- **The stations files:** each made twice, equal. July's again, against the shipped file: segments moved at 6 calibration and 2 test gauges, `lake` at 36 refused snaps, and the two new columns; 336 calibration and 117 test gauges accepted, unchanged. 12 calibration and 2 test gauges take the tree's area, 0.996 to 1.031 of HYDAT's gross. The new release: the same 336, and 2 more test gauges (119).
- **The snap on the three migrations** (`data/checks/station_snap_sweep_20260717.txt`, 26 min 55 s): of 490 stations one moves, 08KD006; none changes acceptance. The database change took 19 s.
- **The release moved no score:** 0 days differ between the releases over 97,992 station-months at the 336 calibration gauges and 7,427 at the 119 test gauges.
- **Acceptance** (`data/checks/wb_fit_accept_20261019.txt`): 30.52 % on both over the same 238 headwater gauges, +0.00 points, ships. `cfu` in both passes, pooled zones `none`, the snow shares and the donor method, the gate passing at 30.52 % against 30.65 % raw.
- **The gauges' area alone** (`data/checks/wb_gauge_area_compare_20260717.txt`), published fit to the fit with it: all gauges 27.451 to 27.410 %, headwater 30.573 to 30.519, nested 17.800 to 17.802, the 12 gauges 22.865 to 21.880.
- **July's figures, the fit before** (HYDAT 2026-07-17, run `042b51cc4a`, scoring code `df3280b5…`), for the lines section 0 no longer carries: all 27.5 %, headwater 30.6 (raw 30.7), nested 17.8 with 71.4 % of them within ±20 %; every fold forced to `other` gives 41.6 % on headwater gauges; the pooled-zone test 46.2 % against 76.3 % on 39 decision gauges; on the 110 test gauges the donor shares' median NSE 0.837 (regression 0.772, blend 0.812); at the 290 gauges it shares with routed PCIC, 27.6 % against routed PCIC's 23.1 %. Its whole text is at tag `fit-20260717-published`.
- **Routed PCIC at the gauges**, 23.1 to 22.3 % over 290, 11.8 to 7.0 % over the 19 largest: the snaps, not the area, since flow over flow cancels it. 08KH006, moved off a side channel onto its river, is all of the second.
- **Against the live tables** (`data/checks/wb_release_changes_20261019.txt`): 3,223,412 watersheds, none lost or gained; the annual depth changes by a median 0.01 mm, by more than 1 % at 14,808 (0.46 %) and more than 10 % at 1,390 (0.04 %), the largest 17.7 mm; the default source moves on 27 of 4,532,843 segments; no printed ratio of the seven major rivers moves.
- **The tables:** monthly 95 min on a busy machine; daily 9 h 42 min on two workers, 246 groups and 2,886,046,240 rows, its days averaging to its months within 1.18e-15, routed months rebuilt with 0 differing.
- **The BUILD** (`data/checks/discharge_publish_20261019.txt`): 4 h 47 min on two workers; 27,113,574,390 values compared, 0 differing; 512 parts, 33.43 GB, 209 byte-identical to the live build's; the other 303 are 24.4 GB. Parts md5 `fad0752471d0bd5c933b0f5a55744492`. 16 GB free at the lowest.
- **Tests:** the full suite, 1,100 tests, 0 failed and 0 skipped on the code the tables are built from (2027-01-01, 13:00 UTC). Run again at 17:49 UTC one live test errored: the provisional archive, refreshed that day, already held the day, and the test's own probe asked for an empty range. The test was mended, not the reader.
- **Review:** three staged rounds on the code (3, 2 and 3 findings, none in the area calculation), ended on a list of every guard and 26 planted defects, 25 caught and one that changes nothing; then seven rounds over the branch. Round 1 found one (the changes script took a table with a drainage missing), rounds 2 to 4 nothing, round 5 six sentences out of 79 in the documents, round 6 one inside round 5's fix. It ended on an enumeration of the 162 tracked reports against the rule that says which fit each stands on.

**Wrong turns:**

- HYDAT was first fetched by script and refused partway (403); the host's `robots.txt` disallows that folder to every agent. No further scripted request was made, and the owner downloaded it by hand (#405 carries what the reader does next).
- The expectation that a change in the scores would come from corrected flows: there was none to come from.
- The daily table's first run, on four workers, was stopped at 47.6 % of its rows after 6.6 hours with the machine out of memory. The script then learned to take up a cut-off run (`WET_DAILY_REUSE=1`).
- The second run was forecast at 57 hours from a rate that took a kept piece to cost as much as a new one; a kept piece costs about a quarter, and the run ended in under 10.
- The daily table's merge writes a second copy of every piece. With 33 GB free against 41 needed, merged groups' pieces were removed as the merge went on, each after its merged file was shown to hold exactly its rows.

## Evidence

`data/logs/393/` in this branch's worktrees (the sweep, the database change and its undo copies, both scoring chains, the tables and the BUILD), to be moved into the main checkout's `data/logs/` before they are removed (owed below).

## Owed

- The upload of the built flow tables, the owner's, before the merge and not after it, once the question in the issue is answered: from this branch's worktree, at a commit whose code is the build's, with the build's settings; the report it rewrites is committed to the branch, and every live file is then checked against the live manifest. If the owner refuses the upload, the pull request stays unmerged
- Once the upload has run: mark #76 done by hand, start #423, and drop and load the monthly table again wherever it is loaded into Postgres
- #389 is marked done by hand when #423's bundles and gauge comparison have landed
- Before this branch's worktrees are removed: move the new run with both fits, both remade stations files, the built tree and the run logs into the main checkout's `data/`, and the run and stations file the published tables were built from together under `data/wb/_pre393/`; then drop the sentence in `CLAUDE.md` that says they are still in the worktrees
- The set-aside copy of the published tree stays until the owner says it can go
- Refresh the reduced bundle of the shipped fit where one is kept

Closed by: the pull request for branch 393-backlog-move-53-the-next-refit-of-the-wa
