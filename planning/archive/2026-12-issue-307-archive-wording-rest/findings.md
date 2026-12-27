# Findings — Backlog move 41: The rest of the archived planning text (#307)

## Issue context

**If we do it:** the archived planning records read cleanly for an outside reader, past the eight READMEs move 36 reworded. **If we never do:** lines in archived working and review records keep naming internal tooling and local paths a reader of this repo cannot open, which is harmless but confusing, and git keeps the old wording either way.

Order: `planning/backlog.md`, move 41. Run `/planning-init <this issue>`: one phase, one PR. It waits on moves 33, 34, 37, 38, 39 and 40, which also edit `CLAUDE.md` (and, for 33 and 39, `planning/archive/`), and follows move 36, merged, whose eight READMEs it does not reword again. A no at its gate closes #301 with the owner's words, and the move is ticked with #301's address in place of a pull request's.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 41, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 47: the rest of the archived planning text

**Why here:** one wording pass over the archive, after move 36's READMEs, no rerun and no code. Counted on 2026-12-06 by a search that misses some forms: at least 115 lines in 61 files name a checker or helper script or the repository that holds them, and at least 141 lines in 85 files hold local filesystem paths. Not counted: other internal tools and scripts named by name, machine names and local config files (some READMEs among them) and internal commands. `planning/backlog.md` and a hand-written line of `CLAUDE.md` name that repository too. Split from move 36, so it joins a move other than that one.

**Touches:** `planning/archive/`, `planning/backlog.md`, `CLAUDE.md`

**Decided at the gate:** whether these records are worth rewording at all, or the rule for new archive READMEs is enough (the owner's); if reworded, which classes, and whether archives written after it are in scope.

| issue | title |
|---|---|
| #301 | Archived planning files still name internal tooling and local paths outside the reworded README lines |


## Member #301

Backlog move 36 (#293) reworded the archived planning READMEs that named an internal checker or the repository that holds it (#282). Other mentions of internal tooling stay in `planning/archive/`, mostly in the working and review records of each issue. This is the remainder, split from move 36 and placed in no move.

Counted on 2026-12-06 by a text search that misses some forms, so each count is a floor:

- at least 115 lines in 61 files naming a checker or helper script, or the private repository that holds them;
- at least 141 lines in 85 files holding local filesystem paths.

Also seen there and not counted: other private tools and scripts named by name, machine names and local config files (in some READMEs too), and internal slash commands.

Outside the archive, `planning/backlog.md` and a hand-written line of `CLAUDE.md` also name that repository.

**To decide first:** whether these records are worth rewording at all, since git history keeps the old wording either way, or whether the rule for new archive READMEs in `CLAUDE.md` is enough.


**Also to decide:** whether that rule covers internal slash commands. It says a check is never named by "the internal tool", while its steps list internal scripts, private repositories and their files.


## Recount at 29af034f, no main movement since the park (2026-12-19)

Counts only; the patterns stay outside the repo. Archive, leaving out move 36's own: internal names 169 lines in 96
files (0 in READMEs); local paths 172 lines in 102 files (4 in READMEs). `planning/backlog.md`: 9 lines. `CLAUDE.md`
above the synced block: 1 line. All match the plan's counts.

After the pass: archive README path lines 4 to 0; archive path lines 172 to 168; archive name lines unchanged (169);
`planning/backlog.md` 9 to 0; `CLAUDE.md` above the synced block 1 to 0. Fourteen lines reworded in six files, and the `CLAUDE.md` rule line that gained the clause is a fifteenth changed line. The
removed-span comparison (numbers and code spans of 13 hunks, removed and added spans stripped as pairs) found none
differing, and failed on one digit and on one code span changed by hand.

The `CLAUDE.md` rule for new archive READMEs gained one clause (decision 4(a)): a command name may be written.
