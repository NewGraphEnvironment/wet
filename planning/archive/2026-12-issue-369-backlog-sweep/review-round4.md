# Code-check round 4 (#369): the sentences round 3's fixes wrote

## Checklist read

- code-check.md: the prose of "A guard that fails toward pass", "A proxy is not the property", "A guard's scope, escape hatches, and remedies" and "One fact derived twice" (the last in full, the other three in their opening paragraphs). The other 10 sections under Mechanisms, and every section after them, were not read.
- code-check-python.md, code-check-r.md, code-check-shell.md, code-check-spatial.md: no section opened; the fix adds no code, and no index line names something it uses.

index, diff and changed files read from file: the fix diff and the #368, #370 and #371 bodies in full; the index by its headings; planning/backlog.md at batches 61 and 62, the Verified paragraph, the open rows and the open moves' Touches; planning/active/findings.md at its measurements and its note.

## Clean

No issues found.

## Claims checked

**1. The province run's minutes**

- planning/backlog.md:1510, "about 19 min from an empty directory, by the first run's log": true. `data/checks/wb_province_run.txt`: the smoke run 16:38:07 to 16:42:14 (4 min 7 s: layers, distances, 2 groups), then the full run 16:43:45 to 16:58:18 (14 min 33 s: the other 244 groups, the accumulation). 18 min 40 s together, with no step counted twice.
- #371, batch 61: true, the same words.
- #370, first checkbox, "about 19 minutes from cached inputs and an empty directory": true, the same sum; the log starts with the inputs cached.
- planning/active/findings.md:70, "14.6 min, after a smoke run ... in about 4 min, so about 19 min from an empty one": true. The refit's `progress.md` gives layers 1.5 min, distances 2.3 min, two groups 12 s, then 14.6 min.

**2. Batch 62's check, and the 91**

- planning/backlog.md:1563-1565, 91 files unchanged since that an unbounded check would also name: true. Derived again at 01ae2839 from the parse trees: 185 files, 34 on the list, 7 table scripts and what they source, 21 files under `R/` reached by a call. 128 are neither reached nor listed: the 37 changed since the tables' commits and 91 unchanged. Counting any use of a name, not only calls, reaches 22 files; the extra one is on the list, so 128 and 91 stand. This counts functions called as well as `source()`, which is what the two trees' tests the sentence cites do. By `source()` alone the unchanged ones would be 108; the bounded count is 37 either way.
- The same, "among them the scripts that make the run and the fit": true. `scripts/wb_inputs.R`, `scripts/wb_stations.R`, `scripts/wb_province.R`, `scripts/wb_validate.R` and `scripts/wb_shape_daily.R` are among the 91.
- The same, "where a change should stop a build": true of today's guard. None of them is on the list, so a change to one stops the build at `scripts/discharge_publish.R:228-232`.
- The bounded check on batch 62's own branch: green once its files are added. It names the 37 and batch 61's new script; with those listed, nothing is left. A file that fails the trace stays off the list by design and is still named.
- planning/backlog.md:1565-1568, red for PR #337 and moves 23, 44, 45 and 47 once they bring main in: follows from the bounded check. PR #337 adds six scripts, and batches 25, 51, 52, 54, 55 and 60 each name a new one in their Touches; all would be files added since the tables' commits, neither reached nor listed. Move 25 is rightly left out: its branch changes three scripts, all on the list.
- The same, none lists the exclusion list among its files: true for the Touches of batches 25, 51 to 56, 59 and 60, and for PR #337's diff.
- The same, the two remedies: they follow. A report does not fail, and a line on the list clears an added script now that the 91 are out of the check.
- #371, batch 62: true and in agreement. It has the same bound ("added or changed since the tables' commits"), the same 91, the same cause and the same two remedies.

**3. What is held**

- #370, second bullet of "Measured on 2026-12-22": agrees with the other copies. The Verified paragraph (planning/backlog.md:258-260) lists the published `fits.rds`, and copies of `aet_winner.txt`, `shape_daily.rds` and the shipped variant's held-out files; it has the whole directory removed, `output/`, `segment/` and `segment_daily/` included. Batch 61 (1513-1518) has `pooled_variant.txt` with the older run's fit, a held `fits.rds`, and `output/` to be made again from the run's upstream means. findings.md:66-67 agrees on `pooled_variant.txt` and `fits.rds`. What is physically held was not checked: it is not visible from here.

**Copies left in the old form**

- planning/backlog.md, #368, #370 and #371: none. Searched for the 14.6 min, the 12 min and 11 min chain, the unbounded check and "what the tables read". The "about 11 min" left in #371 is the scoring chain with the daily shape (7 + 3 + 1), which is right.
- findings.md: the old forms are left only in the drafted umbrella body, the drafted edit to #370 and the drafted patch. The note at line 84 marks the first and the last as drafted, and says #370's body has the corrected list.
- The re-wrap changed no other word: a word diff of the fix shows only the two rewordings in planning/backlog.md.

Private text: this file and the lines the fix added to planning/backlog.md and findings.md were read for home-directory paths, host names, private repository names and credentials. None found.
