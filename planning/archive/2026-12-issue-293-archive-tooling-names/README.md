## Outcome

Backlog move 36 (batch 43, #282): eight archived planning READMEs named an internal checker and the private repository that holds it. Each such line now says what the check does, with its numbers and claim unchanged, the issue 145 README also loses a second private name, and `CLAUDE.md`'s working conventions say to write new archive READMEs that way. The owner kept the pass to READMEs; what remains elsewhere is #301. What we learned: a search pattern written to avoid spelling a name, with one letter in brackets, still spells it to a reader, so a pattern that must not publish names is kept outside the repo; and a count made by that pattern is a floor, not the size of the set its description names.

## Measurement

Lines found by searching for the repository's name as a whole word, or one of its checker or helper script names, under `planning/archive/`:

| | before | after |
|---|---|---|
| READMEs | 8 lines in 8 files | 0 |
| all files | 123 lines in 69 files | 115 lines in 61 files |

The second row is a floor: the branch review found forms the search misses. 10 lines changed in 8 READMEs; for each, the numbers and the remaining code spans were equal before and after, and the comparison failed on one digit changed by hand.

The branch review ran four rounds and ended by enumeration. No finding was in the reworded README lines or the `CLAUDE.md` entry. Wrong turns kept in `findings.md` and the round files: the plan spelled the names it set out to remove, and two sentences about what stays in the archive were corrected, found short again and then cut. The parked baseline commit, already pushed, keeps the earlier spelling.

## Owed

- In `planning/backlog.md`: tick move 36's row (`done: <this PR's url>`) and the batch's `Carried by move 36` box with the same url (the merge step may do both; read the diff to see it did).

Closed by: the pull request for branch `293-backlog-move-36-archived-planning-text-t`
