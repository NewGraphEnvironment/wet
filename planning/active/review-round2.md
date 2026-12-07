## Checklist read

- code-check-python.md: in full.
- code-check-r.md: no section read; no heading names a tool or shape this Markdown-only diff uses. 136 not read.
- code-check-shell.md: "`git diff a..b` compares TIPS", "BSD vs GNU sed/grep portability", "A verification command can be shadowed", "`grep -c` prints the count AND exits 1", "A failed `git fetch`", "A failed `cd`", "`gh api` prints an HTTP error's body". 70 not read.
- code-check-spatial.md: no section read; the diff has no spatial code. 101 not read.
- code-check.md: the prose of all 14 H3 under Mechanisms (table rows skipped), "Documentation Staleness", "Secrets in Committed Files". 23 not read.
- index, diff and changed files read from file (index by its headings; changed files: the reworded lines of the eight READMEs with the text around them, long files cut, and the CLAUDE.md entry with its section; the planning/active files from the tree).

## Findings

- **[severity: security]** commit 510f0c74 (planning/active/task_plan.md:24 and :29, planning/active/review-plan.md:9 at that commit): this commit is not on origin (`git ls-remote` gives 45dcf1b2 for the branch), and its tree still spells the private names on those three lines; its patch adds two of them again. The accepted tradeoff and findings.md:23 cover the pushed baseline only. Pushing the branch as it stands publishes a second copy, and a merge commit carries it into main. The ticked box at task_plan.md:29 ("before every commit of this branch ... returns nothing") is also untrue of 45dcf1b2 and 510f0c74. Combining 510f0c74 and 48029781 into one commit before the first push rewrites nothing already pushed, and no file in planning/active cites either sha. Marginal exposure is small, since the same names stand elsewhere in tracked files.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/active/task_plan.md:49: "4 of them in READMEs, none in the eight" is false. The four READMEs holding a local path are those of issues 77, 99, 101 and 103, and the issue 101 README is one of the eight reworded here (line 18, a path under the home directory, there at ee38c4e1 too). The count of 4 holds. The follow-up issue and PR body are to say what stays, and would leave that line out if they follow this sentence.
  - **Rule:** none

- **[severity: fragile]** planning/active/task_plan.md:49 (and the same claim at :14): "The other `.sh` names in the archive (the run and load scripts) are this repo's own and stay" is false. Of the names the pattern does not match, some are scripts of the upstream fwapg project, and two belong to the repository behind the other private name, in an archived file outside the READMEs. Those two are internal tooling of the kind this move is about, so the follow-up issue should count them rather than treat them as this repo's own.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and held

- At ee38c4e1: 8 lines in 8 READMEs, 123 lines in 69 files across `planning/archive`, 924 tracked files, 55 lines in 35 files for the repository word, 7 lines in 4 files for the other name, 141 lines in 85 files of local paths (55 of them under `/Users/`).
- At HEAD: 0 in READMEs, 115 lines in 61 files, 119 in 62 with the other name, 6 in 3 for that name alone.
- A bare-substring search of planning/active at HEAD for the repository name, the other private name and the checker names returns nothing; the three commit messages carry none.
- 10 lines changed in 8 READMEs; number tokens equal in each; the only backtick spans gone are the removed script and file names. Each reworded line reads alone, with no claim changed.
- The CLAUDE.md change is 8 inserted lines, above the generated part, under "Working Conventions".
- The line numbers in findings.md "The eight lines" hold, and the three answers recorded in task_plan.md match the issue's answered subsection.

## Note, not a finding

- task_plan.md:13 and :25 still give the shorter wordings for the two issue 189 lines; what shipped is the one full phrase, and findings.md:17 says so.
