# Code-check round 4, claims 1 to 50 (#384)

## Checklist read

- `code-check.md`: the prose of all 14 H3s under "## Mechanisms", and "Documentation Staleness": 15 of 39 H3 headings read, 24 not.
- `code-check-r.md` (138 headings), `code-check-shell.md` (77), `code-check-spatial.md` (103): index only. The diff holds prose and no code.
- `code-check-python.md` (9 headings): index only, no Python in the diff.
- index, diff and changed files read from file (of `changed`, the new parts of `planning/backlog.md`, through the branch's own copy and diff).

## Clean

No issues found in claims 1 to 50, in "What was measured" of `planning/active/findings.md`, or in the build entries of `planning/active/progress.md`.

## Claims 1 to 50

| # | claim | source read | condition at the source | verdict |
|---|---|---|---|---|
| 1 | verified 2026-12-26 against 39 open issues | the open issue list (40 now, #385 filed since); the frozen set | the 39 include #384 itself | holds |
| 2 | #382 the one unplaced issue, filed 2026-12-26 by move 25, split from it | #382's body and creation time (00:16 UTC); the placement check run again on today's list prints nothing | #382 has no comments, so there were none to read | holds |
| 3 | premises read against `origin/main` at 6707a795 | `git rev-parse origin/main` | main is still that commit | holds |
| 4 | the report gives the checks' numbers, the pilot's file the transfer cost | `data/checks/scenario_basis_20260717.txt`, both rules; `research/pcic_channel_scale.md`, "Cost" | the cost is at the pilot's pace; the claim quotes no figure | holds |
| 5 | 720 files, 10.6 GiB cached; 2,136 more, about 31 GiB | the cache: 24 sets of 30 files, 10.61 GiB; 89 years x 2 variables x 12 runs; 31.5 GiB | one year of one variable over the Fraser each; "at the same size" is stated. This sentence does not say "over the Fraser"; section 65 gives the same files as the Fraser half's | holds |
| 6 | the job takes a model and scenario, fetches three batches at once with no pause, stops at more than 100 outlets with no series, so TaiESM1 stops it | the job's script on the fork's working branch as fetched today; rule 4 | its one wait follows a failed try; the limit is "over 100", TaiESM1 has 14,605 and every other run 28 | holds |
| 7 | what #382 does not say | #382's body | it leaves `pick` per period open and says nothing of the loader or reader | holds |
| 8 | the loader refuses two default rows, the reader two rows from one source, so neither takes several periods in a scenario | `R/wet_db_load.R`, the picked-row check; `R/wet_segment_monthly.R`, `wet_segment_read()`'s duplicate stop | both within one scenario, per segment and month | holds |
| 9 | moves 49 (PR #381) and 25 (PR #383) merged, nothing move 50 waits on left | both PRs; move 50's row waits on 25 and 49 | merged 2026-12-25 and 2026-12-26 UTC | holds |
| 10 | move 50 claimed, its plan written, nothing built | #379's claim comment; its branch holds one commit, planning files only | — | holds |
| 11 | "PR" | — | split from 12 by the script | no factual claim |
| 12 | #337 open, unchanged since 2026-12-15; 44 and 45 wait on it, 23 on 45 | the PR's update time; the Moves rows | — | holds |
| 13 | "the singles" | — | — | no factual claim |
| 14 | that wait on something outside this file | the Singles list | — | holds |
| 15 | nothing seen to have moved | the cell elevation issue (open, last changed 2026-11-27), the fork's downstream walk decision (open); no single changed since the last pass | "seen": `findings.md` says the others were not asked again | holds |
| 16 | the same seven research files, by words alone, settled before | the research-file size and section check, rerun; the last pass's findings | seven files, each flagged for words and nothing else | holds |
| 17 | no issue | as 16 | — | holds |
| 18 | issues and pull requests across the organisation | searches of the organisation and of six repositories | — | holds |
| 19 | the fork has none for running the CMIP6 runs; its open question could replace the job if PCIC publishes gridded runoff | the fork's open issues and its one open PR, listed whole; the question's body and comment | the body: without gridded runoff for the CMIP6 runs "this option does not exist"; the text carries it | holds |
| 20 | cd's exploration asks to share scenario names, periods and models | its body | "where they can" | holds |
| 21 | crate has none | its open issues listed whole, and a search | — | holds |
| 22 | re-listed 2026-12-26 UTC | progress; #385 filed 10:07 UTC | — | holds |
| 23 | the same 39 open, #337 not merged | today's list less #385 equals the frozen set | — | holds |
| 24 | #384 | this sweep's issue | — | holds |
| 25 | move 51, unticked | the row; the tick run on a copy | — | holds |
| 26 | #385 | the umbrella, open | — | holds |
| 27 | batch 65 | the section and the Order row | — | holds |
| 28 | its title, 1 issue | #385's title and table | — | holds |
| 29 | open | the file's rule: a move waiting only on moves is `open` | — | holds |
| 30 | lane J | moves 24 and 25, the earlier PCIC moves, are J | — | holds |
| 31 | waits on 50 | #385; section 65 | — | holds |
| 32 | fable then opus | the model column's other rows | — | no factual claim |
| 33 | Order row 65 | the Order table's columns | seven, as the rows beside it | holds |
| 34 | #385 | as 26 | — | holds |
| 35 | scenario flows per segment: #382 | #385's table | — | holds |
| 36 | 1 issue | as 35 | — | holds |
| 37 | the owner's, all stored data | section 65's gate; #385; #382's gate heading | loose: the build order, how the job reads PCIC and the upload are the owner's but not stored data. The gate and #385 say "the owner's" alone, and nothing is built differently for it, so it is under this review's bar | holds |
| 38 | a new dataset or new partitions; the older pathways' names | the gate; #382 | "a new dataset" covers two of the gate's three choices, in the tree or apart | holds |
| 39 | the source name for a gridded run | the gate; crate 0.27.0's `segment_monthly`: two sources | — | holds |
| 40 | the period labels | the gate; #382 | — | holds |
| 41 | which rows, each model's or the ensemble's, and its statistic | the gate; #382 | — | holds |
| 42 | how a change is stored | the gate | — | holds |
| 43 | the default source per period | the gate; #382's "`pick` per period"; `research/discharge_publish.md` leaves it undecided | — | holds |
| 44 | TaiESM1 inland or left out | the gate; #382; rule 4, whole in the Fraser, Columbia and Peace | — | holds |
| 45 | the Fraser first or the whole province | the gate | — | holds |
| 46 | how the job reads PCIC | the gate; #382, "How PCIC is read" | — | holds |
| 47 | the upload | the gate | — | holds |
| 48 | headless: none | the column's other rows | — | no factual claim |
| 49 | one stored form and one loader and reader change serve both products | section 65's third paragraph; as 8 | — | holds |
| 50 | follows batch 64: its answer on depth of runoff, area column and code | section 65; #385; move 50's written plan, which decides or builds all three | — | holds |

## `planning/active/findings.md`, "What was measured"

| bullet | source read | verdict |
|---|---|---|
| Unplaced | the placement and member checks; the four older umbrellas' tables against the file's batches | holds |
| #382's numbers (changed in rounds 1 and 3) | the report; 798 MiB for 2,194 series scaled to 48,688 is 17.3 GiB | holds, no time left in it |
| The CMIP5 cache | as claim 5 | holds |
| fwapg's crosswalk job | the script: `xargs -P 3`, a wait only after a failed try, no lock, the 100 limit; the host table in `research/pcic_hydrology.md` | holds |
| Several periods in one scenario | the loader's picked-row check and its key, which has `period`; the reader's stop; `research/discharge_publish.md` | holds |
| crate 0.27.0's schema | the file at that tag | holds |
| Code lists | `air_code_files`, `trait_code_files`; `tf_inputs_code` on PR #337's branch | holds |
| Move 50 | its branch now holds the plan, committed at 09:06 UTC, after this bullet was committed at 08:49 | held when measured, and the section is dated |
| PR #337 | its file list against the Touches lines of batches 64 and 65 | holds, `CLAUDE.md` alone |
| Singles | as claim 15 | holds |
| Peer repositories | as claims 18 to 21, and knowledge | holds |
| Research check | as claim 16 | holds |
| From the Plan review | `scripts/discharge_publish.R` (the change check, the `unlink()`, `scenario=historical`), `publish_forcing`, `scripts/vignette_data_lib.R`, `wet_segment_read()` | holds |

## `planning/active/progress.md`, "Session 2026-12-26, build"

- **Resumed 10:06 UTC; step 5; step 6:** #385 was filed at 10:07:08 and the pass committed at 10:07:25; main has not moved; #384's body holds no answer. The scan before writing was not rerun.
- **Step 7:** rerun: all five open moves tick on a copy, 50 and 51 are ordered, 44 and 45 against 51 are unordered, and no unknown. The model check was not rerun.
- **Step 8:** the one PR a move waits on, #337, is not merged.
- **Rounds 1 to 3:** as their files say. The pilot's fetch log gives 2,194 CMIP6 series in 311 requests, at most 37 outlets each, 34.8 minutes, so 12.9 hours for 48,688; the fork's research gives roughly 1.5 hours, estimated from one 50-outlet request, for a job that asks for up to 500. Section 65 and #385 hold no time now, and #382 holds both with their conditions.

Private text, over the added lines of the three files: home paths, local addresses and tunnel names. None found.
