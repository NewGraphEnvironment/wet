## Checklist read

- `the review scratch copy of index`: in full (1,116 lines, all five index parts).
- `the review scratch copy of code-check.md`: headings read for the whole file; the prose of all 14 H3 sections under "Mechanisms" read (table rows skipped), including "A guard's scope, escape hatches, and remedies", "Written data outlives the fix" and "One fact derived twice" (opening prose and prescriptions; the later evidence tables and remaining paragraphs of those three not read).
- `code-check-shell.md`, `code-check-r.md`, `code-check-spatial.md`, `code-check-python.md`: index parts only (headings and first sentences); full texts not opened (0 of 4 read in full). The one shell-relevant item, line wrapping and sed/git diff traps, was checked directly on the diff (three-dot diff used, word-diff used for the backlog).
- CLAUDE.md rule "An archive README names a check by what it does" (as it now reads, line 168-170) and the synced-block rule "Public-repo text describes the package, and points nowhere private" (in the loaded conventions): read.
- Edit location: the only CLAUDE.md edits are at lines 150 and 170; the BEGIN marker is at line 180, so nothing below it moved.

index, diff and changed files read from file

## Per-line check

Numbers, spans and claims were compared against `git show 29af034f:<path>` through the three-dot diff and a word-level diff.

| # | File and place | Numbers equal | Code spans equal or intended removal | Claim equal |
|---|---|---|---|---|
| 1 | CLAUDE.md README rule, "How to apply" | yes (none) | `readme.md` span removed on purpose (shared-convention name per the archive rule's own pattern) | yes: "the shared README convention's" |
| 2 | archive 101 README, Evidence m4 line | yes (`101`) | the home-relative path to the main checkout's `data/logs/101/` becomes "the main checkout's `data/logs/101/`" (the path is intended to go) | yes: main checkout stays the main checkout |
| 3 | archive 103 README, Evidence m4 line | yes (`103`) | same as row 2 | yes: main checkout kept |
| 4 | archive 77 README, Evidence m4 line | yes (`77`, `2026-10-15`, `#81`) | `wet-16` span kept in the parenthetical; absolute path span replaced by "the #16 worktree's `data/logs/77/`"; the load-script path replaced by "m4's, a script kept outside the repo (`load_db.R`)" (intended removal of the home path) | yes: still the numbered worktree for #16, still the m4 load script, deletion note intact |
| 5 | archive 99 README, Evidence worktree line | yes (`99`) | the home-relative worktree path replaced by "m4's #99 worktree" | yes: still the numbered worktree (the numbered worktree is the #99 one), "not yet moved (Owed)" intact |
| 6 | backlog batch 1, first span | yes | the checker script name removed on purpose; the private repository's possessive dropped | yes: "the research-file size and section check" |
| 7 | backlog batch 1, second line | yes (four files; the four filenames unchanged) | filenames kept | yes |
| 8 | backlog batch 2 | yes ("the same four files") | removal as above | yes |
| 9 | backlog batch 3, first span (wraps) | yes | removal as above | yes: "· the" at line end, "research-file size and section check (six files" next line reads as one phrase |
| 10 | backlog batch 3, second line | yes (six files; #205, #206, #207) | `pcic_hydrology.md`, `fwapg_mad_method.md`, `station_sources.md` unchanged | yes |
| 11 | backlog batch 4 | yes (five files; #181, #183, #184, #206, #207 in unchanged text) | removal as above | yes |
| 12 | backlog batch 5 ("the research / check") | yes (six files) | the checker script name removed; the phrase "the research check" already named the check | yes |
| 13 | backlog batch 6 ("the research check (seven files") | yes (seven files) | same as row 12 | yes |
| 14 | backlog closing paragraph, `NONE` rule | yes | the helper script's span replaced by "the next-move check" | yes: "A `NONE` from the next-move check that names batch sections means those batches have no move yet" still reads as one sentence; the `NONE` span is kept |

Also: the added CLAUDE.md clause ("A command name such as `/code-check` may be written: it says what it does.") sits in the paragraph above the rule's "Why" line and is the only added sentence. The row count of 14 matches the diff: 4 README lines, 9 backlog lines (18 +/- lines in the diff stat), 1 CLAUDE.md line.

Wrapping and markers: none of the changed or neighbouring backlog lines now starts with a list, quote or heading marker. The new line starts are "research-file size...", "check (six files...", "the next-move check...", "the" and "the research"; all are plain prose starts.

Private names: a grep of every line the diff adds in CLAUDE.md, backlog and the four READMEs for home paths, home-relative paths, private repository names and script names returned nothing. The HEAD commit message ("Refs #301, #307", the wording summary and the co-author trailer) names no private repository, host, path or tool. Files touched: CLAUDE.md, planning/backlog.md, the four archive READMEs and planning/active files only; nothing outside scope. Untracked: only the round 1 review file.

Observations that are not findings: (a) row 4 keeps a bare script file name (`load_db.R`), which is wet's own one-off load script on a worktree host, not a private repository tool or a path; (b) the hosts m1 and m4 still appear throughout the archive READMEs and backlog, unchanged by this diff and outside its scope.

## Clean
No issues found.
