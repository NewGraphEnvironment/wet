# Code check, round 3: branch 365-backlog-sweep-2026-12-21 against origin/main (a121b47c)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, and "Documentation Staleness"; the other headings not read (24).
- code-check-spatial.md: "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence", "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; the rest not read (96).
- code-check-r.md and code-check-shell.md: no heading matches the diff, which holds no R or shell code; 136 and 77 not read beyond the index.
- index, diff and changed files read from file

## Mechanism

Each earlier finding is a **dependency list written from memory of the one file being edited, not derived from the lists the code holds**. The text says who calls the snap, who reads the lookup, what an edit stales, or what a rebuild costs. The code already answers each: a search for the function or table, a `*_code_files` vector, a registered rule's fixed inputs. Some of those lists are on an unmerged branch (PR #337) or in another section of this same file (batches 52 and 58), so reading the edited file never shows them.

Every such list in the text this branch wrote, checked against its source:

| place | list | verdict |
|---|---|---|
| Verified paragraph | three internals, one export; the #364 measurement; the state of PR #337 and the fwapg check | holds |
| Moves rows 23, 44, 45, 47 | waits, counts, states | holds; the parser reads and ticks all four on a copy |
| batch 25's prose | what it waited on | holds in the file; #239's body still says the move waits on the closed check. Stale, but its link shows the check closed, so not a finding |
| batch 56, #341 | callers of `wet_station_snap()` | holds against a search of `R/`, `scripts/`, `data-raw/` |
| batch 56, #341 | what an edit to `R/wet_station_snap.R` stales | holds: in no code list on main or on PR #337's branch, only the donor cache |
| batch 56 | why 08KH006 fails | loose: `fwa_indexpoint()` does offer the river's nearest segment, and the snap drops it for having no polygon; #361 has it right. The remedy named is still the right one, so not a finding |
| batch 59, #366, #363 | who names a manifest by an internal | holds (three trees) |
| batch 59, #366 | what an edit to `R/wet_catalog.R` stales | **incomplete: finding 1** |
| batch 60, #366 | what rebuilding the baseline's frame reruns | **incomplete: finding 2** |
| row 60, batch 60, #366, #364 | who reads the lookup, and what a change of area touches | **incomplete: finding 3** |
| #342's Order line | waits and reasons | holds |

## Findings

- **[severity: fragile]** planning/backlog.md:1417-1422 (repeated in #366, batch 59) — batch 59 lists what its edit stales as the published trees' build checks and the departure donor cache. It leaves out #325's inputs cache. On PR #337's branch, `scripts/temp_flow_lib.R`:181-183 (`tf_inputs_code`) names `R/wet_catalog.R` beside `R/wet_station_daily.R`. The cache key is made from those files' md5s, and `tf_inputs_read()` stops when one differs. Exporting the helpers edits that file, a roxygen line included.
  - Why it matters: batch 52 (line 1239) treats this same staling as an owner's gate, because a rerun reads the live provisional archive and can move the reports' numbers. Batch 59 has the same cost and does not say so, and move 47 waits on nothing, so it can land on either side of PR #337. If #325's chain is rerun before batch 59 lands, it is stale again, and that is the cache batch 52 says move 45 reads.
  - Limit: that chain already needs a rerun for another reason. PR #337's reports name frame `edfbc29809` and main's frame is `df0de9be8a`. So the harm is the order of the rerun, not a new one.
  - Fix: one sentence in batch 59 and #366: the edit also stales #325's inputs cache once PR #337 merges, so any rerun of that chain comes after this batch.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: bug]** planning/backlog.md:1453 and the gate at 1461 (repeated in #366, batch 60) — this hits round 2's fix. Batch 60 says rebuilding the frame on the shipped run "reruns the baseline's recovery and scores". Batch 58 in the same file (lines 1384-1392) says a frame change reruns the recovery, the baseline, **the logger pool and the Bayesian alignment check**, and needs **a dated amendment to the logger pool's registered rule**. The code agrees with batch 58: `scripts/temp_baseline_loggers_rule.R` fixes `tbl_gauge_frame <- "df0de9be8a"` and says a run on any other input "is an amendment". `scripts/temp_baseline_loggers_lib.R`:484 stops on another frame, and `scripts/temp_baseline_loggers.R`:87 stops when the province run is not the frame's.
  - Why it matters: the owner is asked at this gate whether to rebuild the frame first, and is not told it means amending a registered rule. A session that follows the text leaves the logger pool's report on a frame that no longer exists, and move 45 may score on that pool. The same cost applies when the area rule moves a frame gauge's segment.
  - Fix: in batch 60, its gate and #366, give batch 58's list (or point to it) and name the amendment as the owner's.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/backlog.md:385, 1442-1446 and the Touches line at 1459 (repeated in #366, batch 60, and in part in #364) — "Every reader of the lookup" is followed by three: the catchment traits, the discharge segment table and the snap. A search for `fwa_streams_watersheds_lut` finds others that a change of area reaches:
  - `scripts/segment_daily_output.R`:126 gives the daily balance its polygon by its own read of the lookup, and `scripts/discharge_publish.R`:305-308 reads it again and holds the published monthly and daily balance to it (lines 592-595 and 695-701). If only `scripts/segment_output.R` learns the new rule, as Touches has it, the publish build's value checks fail and the daily tree keeps the old areas. `scripts/segment_group.R`:414 rebuilds groups through the lookup too.
  - `scripts/temp_baseline_loggers_lib.R` (`tbl_segments_sql()`) gives each logger site its polygon the same way. The count asks only for frame gauges and accepted snaps. One placed logger site is a case: NHG_01FW022 on segment 701462986 (edge type 1250), whose polygon is coded off its own local code. It reads 3,353.0 km² where its neighbours read 3,347.7 and 3,347.6 (local fwapg, read-only, 2026-12-22 UTC). The gap is small there, but the count as written would not find it.
  - Row 60 says "both trees, the segment table and the snap". The air tree does not read the lookup (no match in `scripts/air_publish.R` or its lib); it is staled only through the shared lib file.
  - Why it matters: the owner chooses "rebuild the segment table in this move" from a list that omits the daily table and the publish checks, and the count misses the pool move 45 may score on.
  - Fix: take the reader list from the search. Add the daily table, the publish checks and the logger sites to the prose, the count and the conditional Touches, and say "the catchment tree" for "both trees" in row 60.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fix lands in one of two callers that share a harness"

## Checked and found right

- The five segments and their neighbours, rerun on the local fwapg: 1,103.4 km² through polygon 7653647, 886.0 for the five named candidates. The segments and measures in #364's table match.
- A catchment build prints FAIL when its province run is not the frame's (`scripts/segment_traits.R`:375), and the upload refuses a report holding a FAIL, as batch 60 says.
- `R/wet_catalog.R` and `R/wet_segment_traits.R` sit in the code lists batch 59 names. `?wet_db_load`'s example does type the catchment URL.
- Every backticked path the branch added exists, except the two introduced as new.
- `list`, `lanes`, `free`, `prwaits`, and `tick` and `unwait` on copies, parse cleanly; the only unordered clashes are the three with move 25.
- PR #337 is open and unmerged; the fwapg check is closed; the other repositories named are public.
- No private host, credential or client detail in the diff.
