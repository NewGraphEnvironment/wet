## Outcome

Backlog move 41 (batch 47, #301) asked whether the archive's remaining mentions of internal tooling and local paths were
worth rewording. The owner chose the smallest pass: only the 14 lines a reader is likely to open. Four archive README
lines that held local home paths now name the checkout a log sits in (the main checkout, the #16 worktree, the #99
worktree) or say a script is kept outside the repo; nine lines of `planning/backlog.md` that named an internal checker
or helper script now say what the check does; one hand-written line of `CLAUDE.md` above the synced block names the
shared README convention by its subject. The `CLAUDE.md` rule for new archive READMEs gained one clause: a command
name such as `/code-check` may be written, since it says what it does. Working and review records were left as they are,
git keeps the old wording, and no command line was reworded.

## Measurement

Counted at the branch's start with no movement on main since the plan was parked: archive internal-name lines 169 (0 in
READMEs), archive local-path lines 172 (4 in READMEs), backlog 9, `CLAUDE.md` above the synced block 1. After the pass
the same searches give README path lines 0, archive path lines 168, archive name lines 169, backlog 0 and `CLAUDE.md` 0.
A comparison of the numbers and code spans in each of the 13 changed hunks, with the removed and added spans stripped
as pairs, found none differing, and failed on one digit and on one code span changed by hand. The code check ran three
rounds: the first two found nothing; the third found a review file quoting the names this change removes (reworded
before it was committed) and a count that left out the line carrying the added clause (corrected), and the branch's 13
files were then searched one by one.

## Evidence

The branch's commits; the review round files and verdict in this directory.

Closed by: the pull request for branch 307-backlog-move-41-the-rest-of-the-archived
