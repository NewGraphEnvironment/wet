## Checklist read

- the review scratch copy of index: in full (all five index parts; 1,116 lines read across two pages).
- the review scratch copy of code-check.md: headings of the whole file listed; the prose (table rows skipped) of "A guard's scope, escape hatches, and remedies", "Written data outlives the fix" and "One fact derived twice" read in full. The prose of the other 11 H3 sections under "Mechanisms" was located by heading but not read line by line (11 not read in full); none applies to a wording-only change.
- code-check-shell.md, code-check-r.md, code-check-spatial.md, code-check-python.md: index parts only (0 of 4 read in full).
- Changed files: the committed diff (CLAUDE.md, planning/backlog.md, four archive READMEs) read in full; planning/active/task_plan.md, findings.md, progress.md, review-plan.md, review-round1.md and review-round2.md read in full; HEAD's commit message read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/review-round2.md, lines 18, 20, 21, 22, 28, 30, 36 and 38 — the file quotes, in its per-line table and its "Private names" paragraph, the very names the change removes: local home paths (lines 18, 20, 21), internal check-script names (lines 22, 28, 30, 38), a private-repository name beside the word "dropped" (line 22), and a list of private repository names and script suffixes it grepped for (line 36). It is untracked now, sits in planning/active/, and moves to the public archive with the branch, so it would republish the names this branch exists to remove. It is not part of the known pair (task_plan.md's member-check command and checkout path, progress.md's resume block). Remedy: reword each cited span by what it does (as the README rule does) before /planning-archive, or leave the round file out of the archive; the plan's archive box names this issue's own records but lists only the member-check command and the resume block, so add the round files to it.
  - **Rule:** "A guard's scope, escape hatches, and remedies" (code-check.md, Mechanisms): the leak check ("the name search over the added lines ... finds nothing") covers committed `git diff` lines and the commit message, not the untracked round files that join the branch later; a guard that reads a coarser grain than its property passes on the grain.

- **[severity: fragile]** planning/active/findings.md, last paragraph ("Fourteen lines changed in six files") versus the diff — the diff changes 15 existing lines: 14 reworded (4 README lines, 9 backlog lines, 1 CLAUDE.md line) plus the CLAUDE.md rule line that gained the decision-4(a) clause (numstat 2/2 for CLAUDE.md, 1/1 for each README, 9/9 for the backlog). "Fourteen" and "CLAUDE.md above the synced block 1 to 0" are right for the reworded lines; the sentence does not say the clause sits on a fifteenth, already existing line. The "13 hunks" figure matches `git diff -U0` (13), the six files match, and the 4/9/1 split matches.
  - **Rule:** "One fact derived twice" (code-check.md, Mechanisms): the count is derived from the reworded-line list, not from `git diff --numstat`, so the two sides differ by the clause line; name the producer of the number or say "14 reworded lines and one clause".

## Checked, no defect

- Added lines in task_plan.md, findings.md, progress.md, review-plan.md and review-round1.md: apart from the known pair (task_plan.md's member-check command, progress.md's resume block with its checkout path), no internal script name, private-repository name, absolute or home path, API-key location or machine detail beyond the host labels m1 and m4 appears. The phrase "this machine's memory notes" (task_plan.md, two places) and the "private memory note" (review-plan.md row G3) name no private file or path.
- Known pair, present, to be reworded at archive: task_plan.md (member-check command, line 44) and progress.md (resume block, repo path and worktree command lines 13 to 17 and the block's other command lines).
- Decisions in task_plan.md (1(a), 2(b) not reached, 3(a) not reached, 4(a)) agree with progress.md ("1 a, 2 b, 3 a, 4 a") and with the added CLAUDE.md clause: "A command name such as `/code-check` may be written: it says what it does." says what decision 4(a) says; no command line is reworded in the diff.
- Boxes ticked in task_plan.md match what landed (14 lines, six files, CLAUDE.md clause, 13 hunks). Unticked: /code-check, PWF match, /planning-archive, which is correct at this point.
- Commit messages: d9ff0d13 and 39a56d8e name no private repository, tool, path or host.
- Diff text itself: no private name, path or script name is added in CLAUDE.md, planning/backlog.md or the four READMEs.
