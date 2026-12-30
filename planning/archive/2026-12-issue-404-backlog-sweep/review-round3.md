## Checklist read

- index: in full
- `code-check-python.md`: in full
- `code-check.md`: the prose of the 14 H3 headings under "Mechanisms", table rows skipped (a few long lines and the last part of "A guard's scope, escape hatches, and remedies" were cut in the output); "Documentation Staleness"; the other 26 H3 headings by index only
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's" and "A relation between FWA watershed codes is not a place"; the rest by index only
- `code-check-r.md`, `code-check-shell.md`: by index only; the diff adds prose and one Python script, and no R or shell call

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:2035-2036 — batch 70's upload line says "By then the tree holds the Fraser's published flows, so whichever tree it is, what batch 69 published comes back only from a copy kept first." **This is round 2's fix.** It is false under one answer batch 69's own gate offers, publishing both at once. There (lines 1964-1966) batch 69 publishes nothing, #398 stays open and its upload is placed with batch 70, so no tree holds published Fraser flows when batch 70 uploads.
  - Under that answer, with a tree of its own, the undo is the one this line replaced: delete the tree. In the published tree, what needs the copy is the historical flows, which the line does not name.
  - The owner would be told that flows are live which are not, and that the undo is something it is not.
  - What holds for every answer: if the Fraser's flows are already published, or the scenarios sit in the published tree, the tree as it stood comes back only from a copy kept first. If both halves go up together in a tree of their own, deleting it undoes the upload.
  - Copies: `planning/active/backlog_edits.py:153-154` and the body of #407. Lines 2024-2025 ("Its upload holds the Fraser's parts too ... or it deletes them") assume the same answer; under the other one there is nothing to delete.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:2033-2034 — batch 70's gate says of TaiESM1's inland flows "It can be added later by another upload." That holds only if batch 69 publishes each model's rows and no ensemble. If ensemble rows are published, alone or as the default row, a ninth model changes every ensemble value on the Columbia and Peace, which readers will already have loaded. That is a rewrite of published values, not an addition.
  - The owner would leave TaiESM1 out believing the choice costs nothing to reverse. It is a stored-data question, and the ensemble is an answer batch 69 offers twice (lines 1981 and 1983).
  - What holds: the model's own rows can be added later; any published ensemble inland changes when they are.
  - Copies: `planning/active/backlog_edits.py:151-152` and the body of #407. Not inside an earlier fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The mechanism, and where it reaches

**Mechanism:** a sentence worked out under one answer to an open gate question, or at one moment, and written with no condition. The second form is a set named by something near its definition. Batch 70 is the most exposed, because every answer of batch 69 is an input to it. Both findings are in batch 70's gate, and both depend on an answer to batch 69's.

The list: every sentence or question in the added text of `planning/backlog.md` that gives a remedy, an undo, a wait, an order or a consequence of an answer, or names a set with a count. Closely joined sentences are one entry. **44 entries: 2 false (above), 4 loose with no consequence for a build, 38 hold.** Each was read against (a) the gate's answers, (b) the moments: before and after each of the refit's two pull requests, before and after move 54, with batch 70 or without, and (c) the code's definition.

| # | place | sentence | verdict |
|---|---|---|---|
| 1 | Verified | 1,011,999 Fraser segments with a value | holds: the scenario report's `value` column, all 48 run-periods |
| 2 | Verified | 16 whole runs; 14,577 missing coast outlets | holds: rule 4, as #399 and the fork's issue quote it |
| 3 | Verified | 154 of 209 stations; no 2026 air yet | not measured again; agrees with #401 |
| 4 | Verified | moves 23 and 53 claimed "when this was read" | holds: dated |
| 5 | Verified | "nothing outside this repository bears on the four" (**round 2's fix**) | loose: true of the issues searched, not of the waits. #401 waits on cd's 2026 air and #398 on a crate release, both stated elsewhere in the text |
| 6 | row 55 | waits on no move | holds: only the published-tree answer waits, and the batch and its gate say so |
| 7 | row 56 | waits on 54, 55 and the fork's runs, or the answer not to run them | holds: the same in #407 |
| 8 | Order 69 | one crate release, one loader and reader change | holds under each answer |
| 9 | Order 70 | takes batch 68's rule and batch 69's form | holds |
| 10 | batch 69 | 1,012,101 segments, twelve runs, four periods | holds; 102 of the segments have no value |
| 11 | batch 69 | no answer needs a request to PCIC | holds: period, statistic, coverage and change all come from kept files |
| 12 | batch 69 | 2071–2099 is one accumulation a run, 29 years where the script wants 30 | holds: `n_cached == 60L`, two files a year |
| 13 | batch 69 | a crate release comes first | holds: schema at v0.28.0 |
| 14 | batch 69 | the loader refuses a second default row, whatever its period | holds: `R/wet_db_load.R`, grouped by id and time |
| 15 | batch 69 | the reader stops on a second row, and on a scenario lacking a source | holds; a table loaded for some groups is let through |
| 16 | batch 69 | the loader too, if each model has a default row | holds |
| 17 | batch 69 | in the published tree: 33 GB beside them, a new digest, Gosnell reports run again | holds for new parts and for a new dataset |
| 18 | batch 69 | what a tree of its own needs | loose: the body says the bucket is "probably" opened, the gate says it is needed |
| 19 | batch 69 | own tree: shares nothing with move 53's upload | holds: another prefix |
| 20 | batch 69 | published tree: move 53's or 54's upload would delete the parts | holds: the stale-key delete in `scripts/discharge_publish.R` |
| 21 | batch 69 | under that answer it builds and uploads after move 53, and later builds carry the parts | holds before and after move 54 |
| 22 | batch 69 | run with `WET_HYDAT_RELEASE=20260717` once the release moves (**round 1's fix**) | holds: the shipped-release stop in `scripts/pcic_routed_lib.R` is inside a function this script does not call |
| 23 | batch 69 | the second pull request makes the bundle again; needs the old one, committed (**round 1's fix**) | holds; move 54's Touches make it again too, and the remedy is the same |
| 24 | batch 69 | rule 5's report is not made again | holds: the owner's answer in move 53's plan keeps scenario work on July's record |
| 25 | batch 69 | the edge is counted with no CMIP6 run, so nothing is withdrawn later | holds for either product taking the edge |
| 26 | batch 69 | which files stale the air and catchment uploads, and which two reports become records | holds: read in the four code lists |
| 27 | batch 69 | at once with batch 70: #398 stays open, its upload placed there | holds, and is what makes entry 41 false |
| 28 | batch 69 | the last period's years told to the fork before it builds a period of its own | holds; the fork's issue is stricter, building only 1981–2010 before then |
| 29 | gate 69 | published tree: later uploads carry the parts, this one waits; own tree can be deleted | holds |
| 30 | gate 69 | 2070–2099 shares 2070; 2071–2099 averages 29 years | holds |
| 31 | gate 69 | 631 or 105 million rows; adding the models later is another upload | holds: 631,487,376 and 105,247,896. The second is one row a pathway |
| 32 | gate 69 | a change as a column rewrites every historical part | holds: limited to "a column of today's dataset" |
| 33 | gate 69 | 12,248 segments off their polygon's own line, side channels among them (**round 1's fix**) | holds: `!seg$own_line` with a value; the same in the Order row, #398 and #406 |
| 34 | gate 69 | 5,239 segments partly outside PCIC's cells | holds: `coverage < 1` with a value |
| 35 | gate 69 | own tree undone by deleting it; published tree only from a copy | holds for the first upload. New parts alone leave the historical parts in place, so the second half is cautious |
| 36 | batch 70 | a run built before the mend is built again, though not fetched again | holds: the fork's issues |
| 37 | batch 70 | a last period built early is built again if batch 69 settles on others (**round 2's fix**) | holds for both answers; the same in #407 |
| 38 | batch 70 | if the job is not run, the move goes back to a pass | holds: row 56 names that answer |
| 39 | batch 70 | 1.5 hours, or about 13 and 4 more | holds: 48,688 outlets at 37 a request is 3.7 hours of pauses |
| 40 | batch 70 | its upload holds the Fraser's parts, or it deletes them | loose: assumes the Fraser went first; vacuous otherwise |
| 41 | gate 70 | the upload's undo (**round 2's fix**) | **false** under "at once" |
| 42 | gate 70 | TaiESM1 can be added later | **false** where ensemble rows are published |
| 43 | #332 | 40 of 209 covered, 100 needed, 11 more groups | not measured again; as its issue |
| 44 | #401, #330 | the scoring waits on 2026 air; #330 follows move 23 | loose for #401: the logger sites do not wait on it, though the test is one. #330 holds |

Entries 5, 18, 40 and 44 are the loose ones. Entries 3 and 43 are counted as holding on the branch's own record.

## The fixes, and the text against itself

- **The five fixes:** the two of round 1 hold clause by clause. Of round 2's three, the last-period sentence holds, the Verified ending is loose (entry 5), and the undo is false under one answer (entry 41).
- **#406 and #407** hold their batch sections word for word, compared by script, so both findings are in #407 too.
- **#398, #399, #401 and the fork's issue on the CMIP6 runs** agree with the file on the waits, the order, the counts and the owner's questions. One gap: #398's item 5 asks which statistic the ensemble takes, and batch 69's gate mentions "the statistic chosen" without asking for it. A plan that reads #398 meets the question.
- **Tables:** the open Moves rows and Order rows 60 to 70 each have the same number of cells. The placed count adds to 30.
- **Private text:** the diff was searched for home paths, addresses, credentials, machine labels and other repositories' names; one hit, planning/active/progress.md, a private repository named bare in the copied resume message, a form the repo's rules allow. Nothing to report.
