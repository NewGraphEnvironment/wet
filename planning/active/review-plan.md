# Plan review for #429 (2027-01-02)

Blockers raised: 2
Owner forks: 0
Second review blockers: 1
Second review owner forks: 1

A fresh reader went over the plan, the issue and the code. Each finding was checked before it was taken.

1. Blocker: a file that states `GMT-08:00` from winter 2026–27 on lost its clock, and its readings with it. Reproduced on made-up files (`findings.md`). Folded: the table of how a file settles, three tests.
2. Blocker: an assumed winter went unmarked where a file settles as `-7`. Reproduced. Folded: the mark follows what the clock rests on, by header and by neighbour; tests for both.
3. Gap: an hour skipped the next March is evidence. Folded: a rule of `wet_logger_winters()`, in place of the draft's refusal to use it.
4. Gap: `fell_back` was not passed at every call. Folded: the calls are named, with a neighbour test.
5. Gap: step, phase, and where a winter starts were left open. Folded: each is defined, with tests.
6. Gap: steps that do not divide an hour show the change another way. Folded as a comment; read as assumed.
7. Gap: the mark did not reach the series' report. Folded: listed there where there is one.
8. Gap: a run two files hold kept the first one's evidence. Folded: a run says each file's winter.
9. Gap: words left to the builder. Folded: taken out, or decided.
10. Assumption: the cost was measured over the whole year. Measured again; the winter figures lead.
11. Assumption: the text put 02:00 on 2026-03-08 at UTC-7 where the test said skipped. Corrected.
12. Assumption: nothing reads local stamps of 2026 through the pin's functions today. Confirmed; the two sentences that said otherwise are corrected.
13. Assumption: the pin will now stop on a stamp before 2007. Said to be meant.
14. Acceptance: a test compared a wrapper with what it wraps. Folded: written-out stamps.
15. Acceptance: 2007 to 2025 was not held in the suite at the skipped and repeated hours. Folded.
16. Acceptance: the scratch pin run proves less than it said, and the bare script writes over tracked files. Folded: how to call it, and which comparison counts.
17. Acceptance: the clock table test depends on where a run ends. Folded: the ends are written out.

## Second review

A second fresh reader, over the corrected plan, without these notes.

1. Blocker: a `GMT-07:00` winter file took UTC-7, assumed, before its neighbours were asked, where today they settle it at UTC-8. Reproduced (`findings.md`). Folded: neighbours come before the assumption; the case is a test.
2. Gap: the same for a file already `local` with an untold winter. Folded in the same step.
3. Gap: a `GMT-08:00` header on a local file says its computer still fell back. Folded as a step. A second winter is still told on its own, and the plan says why.
4. Gap: two detectors could disagree on one change. Reproduced. Folded: from November 2026 the winters' verdict alone decides.
5. Gap: neighbours with different `fell_back` were undefined. Folded: each is its own candidate.
6. Gap: rows missing from the table. Folded.
7. Gap: a record that fell back but holds 02:00 in March. Kept as rule 1 has it, and said.
8. Gap: no tolerance for stamps some seconds off. Folded: to the minute.
9. Ordering: a merge of `main` after the checks. Folded: the logger tests run again.
10. Assumption: the count of 46 exports covers both headers. Corrected.
11. Assumption: a fixed UTC-8 `GMT-08:00` file has no precedent held. Said.
12. Assumption: four calls, not three. Corrected.
13. Scope: the winters' function had no caller in `R/`. Folded: it moves beside the pin.
14. Acceptance: the test helper could not make a local file that did not fall back. Folded.
15. Acceptance: `ubr_changes()` must keep its shape and text. Folded: it does.
16. Acceptance: the report's search for the mark was held by no test. Folded: one constant, one test.

The reader raised no owner fork. The one counted is the session's own: three blockers in two readings all lay in the part no file needs yet, so how much of it to build now is put to the owner (`task_plan.md`, "Open decisions").

## Files the plan names

```
R/wet_logger_daily.R
data-raw/temp_loggers_ubr.R
tests/testthat/test-wet_logger_daily.R
tests/testthat/test-temp_loggers_ubr.R
scripts/temp_loggers.R
scripts/temp_baseline_loggers.R
scripts/temp_baseline_loggers_lib.R
data/checks/temp_baseline_loggers.txt
data/checks/temp_loggers_ubr_20261204.txt
data/checks/temp_loggers_nhg_15053907.txt
inst/extdata/temp_loggers/ubr_20261204_clock.csv
research/station_water_temperature.md
CLAUDE.md
NEWS.md
```
