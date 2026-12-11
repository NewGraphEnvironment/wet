## Checklist read

- code-check-python.md: in full.
- code-check-r.md: no section read; no heading names a tool or shape this Markdown-only diff uses. 136 not read.
- code-check-shell.md: "`git diff a..b` compares TIPS", "BSD vs GNU sed/grep portability", "A failed `git fetch`", "A failed `cd`", "`gh api` prints an HTTP error's body", "A verification command can be shadowed", "Over Tailscale SSH to a Mac". 70 not read.
- code-check-spatial.md: no section read; the diff has no spatial code. 101 not read.
- code-check.md: the prose of all 14 H3 under Mechanisms (table rows and evidence blocks skipped), "Documentation Staleness", "Secrets in Committed Files". 23 not read.
- index, diff and changed files read from file (index by its headings past the first 150 lines; changed files: the archive READMEs and the CLAUDE.md lines around the new entry, long lines cut; the planning/active files from the diff).

## Findings

- **[severity: security]** planning/active/task_plan.md:24 and planning/active/review-plan.md:9: the private repository's name still stands in plain letters on both lines, inside a longer underscore-joined identifier (on line 24, one alternative of the grep pattern; on line 9, an example token). This makes task_plan.md:7 false ("this plan names neither the repository nor its scripts ... does not spell it"). `/planning-archive` will move both files into `planning/archive/`. The recorded guard (task_plan.md:29, ticked) passes on them because its word boundary does not match before an underscore, and the identifier is not one of the forms it lists. Both lines are in commit 45dcf1b2 as well as HEAD, and the branch is already on origin, so an edit fixes the tree and not the history. Marginal exposure is small, since the generated part of CLAUDE.md in this repo already carries that name; the fault is that the change which removes it adds it again and says it did not.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A proxy is not the property"

- **[severity: security]** planning/active/task_plan.md:24 and :29: wrapping one letter of a name in a character class stops the grep from matching its own text, but a person still reads every name. These two lines publish the repository name, its checker and helper script names, and the other private name. The claim at task_plan.md:7 and the "Blocker folded in" at review-plan.md rest on the opposite. The step at task_plan.md (`/planning-archive`, then the same pattern over the new directory "returns nothing") cannot fail on these, by construction, so the new archive directory will carry the names this task exists to remove. A fix is to keep the pattern outside the repo (a scratch file), describe it in words in the plan, and grep for bare substrings with no word boundary.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "Verification that reads its own output"

- **[severity: fragile]** planning/active/review-plan.md:9: "The live `planning/backlog.md` names the repository on 8 lines" does not hold. Measured at ee38c4e1 and at HEAD, 4 lines of that file name the repository, 9 lines match the plan's whole pattern, and 8 is the count of lines naming the repository or one of its checker scripts. task_plan.md:17 words it as "the repository and a checker (8 lines)", which is the reading that holds; line 9 of the review should say the same.
  - **Rule:** none

## Checked and held

- Base: 8 lines in 8 READMEs, 123 lines in 69 files across `planning/archive`, 924 tracked files, 55 lines in 35 files for the repository word, 7 lines in 4 files for the other name, 55 lines of `/Users/<name>/`.
- HEAD: 0 in READMEs (also 0 for the repository name as a bare substring), 115 lines in 61 files, 119 in 62 with the other name, 6 in 3 for that name alone.
- 10 lines changed in 8 READMEs; each reads alone, with no number or claim changed.
- 17,681 is `wc -w` of the water balance note before the rewrite (d93397da).
- The new CLAUDE.md entry sits above the marker, is accurate and contradicts no rule there.
- Not reproduced: the 141 lines in 85 files of local paths, whose pattern the plan does not give.

## Note, not a finding

- The reworded line 19 of the issue 145 README still carries a machine label and a per-user configuration detail. Such labels are widespread in archive READMEs and outside the decided scope, but the plan's pattern does not match them, so the follow-up issue would miss them unless it names them.
