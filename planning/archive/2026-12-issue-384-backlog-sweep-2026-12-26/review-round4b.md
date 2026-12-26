# Round 4b: enumeration of claims 51 to 101, issue #385's body, and #382's cost sentences

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped, lines cut at 600 characters), and "Documentation Staleness". The other headings of the standalone rules were not read in full.
- code-check-spatial.md: "FWA lookup area follows watershed codes, so side channels get the river's". 102 others not read.
- code-check-r.md, code-check-shell.md: none in full (138 and 77 headings); the diff is prose and uses no R or shell.
- code-check-python.md: not read; no Python in the diff.
- The index was searched by term, not read line by line. The backlog diff was taken from git and its 69 added lines checked present in the round's `diff`; the new parts of the changed file were read in the branch.

## Clean

No issues found. All 51 numbers have a row; 48 hold and 3 (52, 54, 70) carry no factual claim.

| # | claim | source read | condition the source attaches | verdict |
|---|---|---|---|---|
| 51 | PR #337 shares `CLAUDE.md` alone; second to merge brings main in | PR #337's file list against the Touches line | the list as of 2026-12-26; the PR last moved 2026-12-15 | holds |
| 52 | heading 65 | - | - | no factual claim |
| 53 | "Scenario flows per segment" | #382, #385 titles | - | holds |
| 54 | carried by move 51, #385 | Moves row 51, #385 | - | no factual claim (pointer agrees) |
| 55 | #382 builds what move 25's two checks cleared | `research/pcic_scenarios.md`, `scenario_basis_20260717.txt` | rule 4: 16 of 18 runs whole; rule 5: the Fraser at 73 gauges, 1981-2010 | holds; TaiESM1's exception is in 58 and 97 |
| 56 | three periods, annual and monthly | #382 "Periods" | CMIP5 files end 2099-12-31 | holds |
| 57 | a value, and a change from the same run's own 1981-2010 | #382; `pcic_scenarios.md` rule 5 (pathways differ before 2006) | never the other pathway's, nor the historical run's | holds |
| 58 | CMIP5 Fraser 6 x 2; CMIP6 coast, Columbia, Peace 9 x 2; TaiESM1 no coast | `pcic_hydrology.md` "Gridded runs"; rule 4 table | TaiESM1 lacks all 14,577 coast outlets in both runs | holds |
| 59 | waits on move 50 for three things | Moves row 51, section 64, #379, #385 | - | holds |
| 60 | depth answer, `area_source`, the code applying the rule | #374, #379 decision 1, section 64 | the depth question is open at #379's park | holds |
| 61 | the Fraser's flows need all three | `segment_output.R`'s lookup join as section 64 describes it; accumulated runoff reaches a segment by the same lookup | - | holds |
| 62 | the routed half needs them only for depth of runoff and the column | the fwapg job's weights (flow does not use the lookup area); #374 (`runoff_mm` does) | - | holds |
| 63 | probably more than one PR, two halves | #385 says the same | plan statement | holds |
| 64 | the Fraser half needs nothing from fwapg | #382 "By domain"; `scenario_basis.R` | read as no fwapg work; it still reads fwapg's tables | holds |
| 65 | 2,136 files, about 31 GiB, paced, locked, that transport, month by month | fetch log of #169/#241: 720 files, 10.61 GiB; 89 years x 12 runs x 2 variables = 2,136; 31.5 GiB; `scenario_basis_lib.R` | same file size, one year of one variable over the Fraser each | holds |
| 66 | crosswalk job for up to 18 runs, about 17 GiB each (reworded in rounds 1 and 3) | `pcic_channel_scale.md` "Cost"; the #168 log recomputed: 2,194 series, 797.7 MiB, 17.3 GiB at 48,688 outlets | a run with a series at every one of the 48,688 outlets | holds; see note 1 |
| 67 | another host, robots.txt refuses every agent, three batches, no pause, no lock; the owner's to settle | `pcic_crosswalk.sh` (host, `xargs -P 3`, sleeps only after a failure); `pcic_hydrology.md` host table; #382 | robots.txt as read 2026-11-25, not re-read here | holds |
| 68 | no fwapg fork issue carries it; the open question could replace the job if PCIC publishes gridded runoff for CMIP6 | the fork's open issues and PR; fwapg#28's body | #28 makes gridded CMIP6 runoff its own condition; `pcic_hydrology.md`: none in the portal on 2026-11-25 | holds |
| 69 | one session reads from PCIC at a time | `channel_scale_lib.R` lock | only scripts that source that lib honour it | holds as a plan rule |
| 70 | "What the build meets, read for this pass." | - | - | no factual claim |
| 71 | loader refuses two default rows; reader stops on a second row | `wet_db_load()` (`pick`, grouped by id and month in a scenario); `wet_segment_read()` | loader looks at `pick` rows only; reader's key is source, segment, month | holds |
| 72 | periods need both changed; models the reader, and the loader if each has a default | the same two; the loader's primary key holds `forcing` and `period` | - | holds |
| 73 | the reader asks for every source it knows, and stops where one is absent | `wet_segment_sources()`, `wet_segment_read()`, `wet_segment_pg()`, `wet_segment_parts()` | when `source` is not given; a table loaded by group reads as missing instead | holds; the default call is what would break |
| 74 | crate: several periods allowed, one default row per segment, month, scenario; no RCP name, no source for accumulated gridded runoff; a release first in either half | `segment_monthly.yaml` on crate's main (2026-12-25) | - | holds: the one-default-row wording binds the routed half too |
| 75 | one manifest from one tree; historical parts, 33 GB, needed; the script empties the tree, writes historical alone | `discharge_publish.R` lines 138-150 (deletes keys the manifest lacks), 312, 315; `discharge_publish.md`: 512 parts, 33.35 GB | parts only; `fit/` is 1.46 GB more | holds |
| 76 | the live digest changes with no historical value moved; batch 64's list gone through again | `wet_catalog_digest()` as documented (over all parts); section 64 | - | holds |
| 77 | a separate tree needs its own variable name and probably the bucket opened | `wet_catalog_tree()`, `wet_id_check()`; `discharge_publish.md` "fresh-bc policy" | anonymous reads are opened by prefix, `discharge/*` | holds |
| 78 | catalog and loader in both code lists, the monthly reader in the catchment list | `air_code_files`, `trait_code_files` | - | holds; the air list lacks the monthly reader, as said |
| 79 | those two also key | `tf_inputs_code` at PR #337's head | - | holds |
| 80 | #337's inputs cache, if merged | the same: ten files, `R/wet_db_load.R` not among them | only if merged | holds |
| 81 | cd's open exploration asks to share names, periods and models | cd#159, open | "where they can" | holds |
| 82 | the answers are told there | - | plan statement | holds |
| 83 | split from move 25 | #382's first paragraph; Moves row 51 | - | holds |
| 84 | members: #382 | #385's table, the Order row | - | holds |
| 85 | the unconditional files | each checked on disk: 16 exist, the 4 called new do not | - | holds |
| 86 | the shared test tree's two files | both exist | only if it gains a scenario | holds |
| 87 | the published tree's files | all five exist | only for new partitions or a dataset in that tree | holds |
| 88 | the separate tree's files | the two called new do not exist; `inst/receipt/` names each declaration by tree ID | only for a separate tree | holds |
| 89 | gate, the owner's | #385 | - | holds |
| 90 | three places to store it | #382 (two of them); 75 and 77 above | #382 leaves out the separate tree, which this adds | holds |
| 91 | scenario names for CMIP5; a `source` that is neither of today's | crate schema: `pcic_routed`, `wet_balance` | - | holds |
| 92 | 2070-2099 and 2041-2070 share a year | arithmetic; #382 | 2070 | holds |
| 93 | each model's rows or the ensemble's; median and range | #382 "Decided at the build's own plan gate" | - | holds |
| 94 | how a change is stored | #382 asks for both forms, leaves the storage open | - | holds |
| 95 | in flow or in percent | the same | - | holds |
| 96 | the default source per period | #382 "`pick` per period" | - | holds |
| 97 | TaiESM1 inland needs the job changed, or left out | rule 4; the job's stop past 100 outlets with no series | whole in the Fraser, Columbia and Peace | holds |
| 98 | how the job reads PCIC | #382, claim 67 | - | holds |
| 99 | Fraser first or all at once; the second waits on the job | #385, claims 64 and 66 | - | holds |
| 100 | the upload | Order row 65 | - | holds |
| 101 | the boundary check before the second is published; a Fraser alone says it was not run | #382 "The Fraser's boundary" | #382 sets no time for it; this adds one, no conflict | holds |

### Issue #385 against section 65

Compared by script with white space folded: the body text (from "#382 builds what" to "than that one."), the whole Touches line and the whole gate are in #385 word for word, the reworded transfer-cost sentence among them. What #385 adds was read by itself:

- "If we do it" and "If we never do": #382's words.
- Waits on move 50 (#379) for the three things: agrees with claim 60.
- Shares `CLAUDE.md` with moves 44 and 45, and `research/README.md` with 45: the Touches lines of batches 51 to 56 give exactly that (52, 53 and 54 name `CLAUDE.md`; 54 names `research/README.md`).
- The member table's title is #382's title.

### Issue #382's cost sentences ("By domain", rewritten in round 3)

| sentence | source | verdict |
|---|---|---|
| 18 runs, about 17 GiB of series each | as claim 66 | holds; note 1 |
| 13 hours a run is the pilot's pace, at most 37 outlets a request, one at a time | #168 log: the 311 CMIP6 requests that returned series took 34.8 minutes for 2,194 series, largest 37 outlets; 12.9 h at 48,688. Refused requests, up to 62 outlets, are outside the pace | holds |
| the job asks for up to 500 outlets a request, three at once | `pcic_crosswalk.sh`: `BATCH=500`, `xargs -P 3` | holds |
| its own estimate, not yet tried on a CMIP6 run, is roughly 1.5 hours | `pcic_routed_flow_periods.md` "CMIP6 runs": scaled from one 50-outlet request (34 s against 11 s for PNWNAmet); "None has been built" | holds |
| CMIP5 gridded with `wet_pcic_monthly()`, accumulated as the pilot does | `scenario_basis.R`; `pcic_scenarios.md` rule 5 | holds, and agrees with claim 65 |
| the 1981-2010 files of all 12 runs are cached, three periods to fetch | #169/#241 log: 720 files, 12 runs, 1981 to 2010 | holds |

The two times now stand with their own conditions, and section 65 and #385 carry neither. `planning/active/findings.md`'s "#382's numbers" bullet gives the size alone and names its source.

### Note, not a finding

1. "About 17 GiB each" is the size of a run with all 48,688 series. TaiESM1's two runs lack the 14,577 on the coast, so they are about 12 GiB each. It overstates two optional runs by about 5 GiB each and changes nothing a session would build. It is in section 65, #385 and #382 alike.

### Private text

Searched the added planning lines and both issue bodies for home paths, machine labels and remote-login commands: none.

Not probed: PCIC's robots.txt was not fetched again, and no request was made to PCIC.
