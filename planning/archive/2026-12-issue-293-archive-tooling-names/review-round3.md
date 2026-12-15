## Checklist read

- code-check-python.md: in full.
- code-check-r.md: no section read; the diff is Markdown only and no heading names a tool or shape it uses. 136 not read.
- code-check-shell.md: "`git diff a..b` compares TIPS", "BSD vs GNU sed/grep portability", "A verification command can be shadowed", "`grep -c` prints the count AND exits 1", "A failed `git fetch`", "A failed `cd`", "`gh api` prints an HTTP error's body". 70 not read.
- code-check-spatial.md: no section read; the diff has no spatial code. 101 not read.
- code-check.md: the prose of all 14 H3 under Mechanisms (table rows and evidence blocks skipped), "Documentation Staleness", "Secrets in Committed Files". 23 not read.
- index, diff and changed files read from file (index: its opening sections and headings).

## Mechanism

One hand-written search pattern serves as the definition, the guard and the evidence. The prose then speaks about the set its **words** describe (every checker or helper script, home-directory paths, READMEs that name internal tooling, what the check flags), while every number and "the rest are ..." sentence comes from what the **pattern** matched, or from the instances the author happened to look at. The two agree on the lines that were reworded and part everywhere else. Each round re-ran the same pattern, so it reproduced the numbers and could not contradict them. The round 2 fixes corrected the two sentences named and kept the pattern they were measured with.

## Set enumerated

- Sentences this branch wrote or changed: **299 sentences on 210 lines**, in `CLAUDE.md`, six `planning/active/` files, eight READMEs, the two bodies and three commit messages. Split mechanically from the diff and the files; verdicts at the end.
- Commits in 45dcf1b2..HEAD: **2** (message, patch, `planning/active` tree, changed file names).

## Findings

**1. The line counts are short, and the follow-up would carry them.** `followup.md:5`; `pr_body.md:11` and `:15`; also `task_plan.md:18`, `:24`, `:49` and `review-plan.md:12-13`.
The stated definition is the repository's name as a whole word, or a checker or helper script name. The pattern actually run leaves out one Python helper script of that repository (`planning/archive/2026-11-issue-165-article-bundles-maps/progress.md:11`, `task_plan.md:11` and `:31`), and it matches shell scripts only with their extension, so four lines that name a checker without one are missed (issue 209 `progress.md:63`, issue 210 `progress.md:25`, issue 189 water-balance `progress.md:66` and `:75`).

| under `planning/archive/` | claimed | measured |
|---|---|---|
| before | 123 lines in 69 files | 130 in 74 |
| after | 115 in 61 | 122 in 66 |
| after, with the second name | 119 in 62 | 126 in 67 |

The README figures hold (8 before, 0 after).
- Rule: code-check.md "A proxy is not the property"
- Inside a fix for an earlier round: no

**2. The corrected sentence about the other script names is still false.** `task_plan.md:14`.
It says the unmatched names are this repo's run scripts or fwapg's, apart from two. At least one is the first private repository's own helper (finding 1), and others belong to other projects (a sibling package's snow backfill script; another group's database loader, named in the archive).
- Rule: code-check.md "A guard's scope, escape hatches, and remedies"
- Inside a fix for an earlier round: yes (round 2)

**3. Local paths: five READMEs, not four, and two of the eight, not one.** `followup.md:7`; `task_plan.md:49`; the message of 34db135d (unpushed); `review-round2.md:15`.
141 lines in 85 files is what `/Users/` plus the projects folder matches. It does not match other `~/` paths, although the follow-up says "a home directory or a projects folder". With them it is 172 lines in 107 files, 5 of those lines in READMEs. The fifth is a home-directory config path on `planning/archive/2026-10-issue-145-station-flow-retitle-cite-writing/README.md:19`, one of the eight and a line this pass **did** change. So "one of those ... among the eight, on a line this pass does not change" is false. Either recount, or word the follow-up as exactly what was matched.
- Rule: code-check.md "A proxy is not the property"
- Inside a fix for an earlier round: yes (round 2)

**4. Archive READMEs still name internal tooling, and the follow-up says they were reworded and does not list them.** `followup.md:1` and its bullet list.
"reworded the archived planning READMEs that named internal tooling" is wider than what was done:
- `planning/archive/2026-09-issue-5-scope-split/README.md:19` names a private repository, an internal tool, by name. The hand-written part of `CLAUDE.md` deliberately calls that tool only "NGE's internal snapshot tool". The same name is on further archived lines (issue 5 `issue_drafts.md`, issue 11 `findings.md` and `task_plan.md`, issue 53 `task_plan.md`). It is a third private name, which no pattern here held and neither body mentions.
- 22 lines in 19 archive READMEs name internal slash commands, which an outside reader cannot open either. The new rule says "never by the internal tool", so the README this issue is about to write should not repeat them.

Narrow the sentence to the checker and its repository, and add the snapshot tool (without its name) to what stays.
- Rule: code-check.md "A guard's scope, escape hatches, and remedies"
- Inside a fix for an earlier round: no

**5. The PR body misdescribes what history keeps.** `pr_body.md:17`.
"spells the names in its search pattern, with one letter of each in brackets": at 45dcf1b2 the first repository's name also stands in plain letters inside longer identifiers, in the pattern (`task_plan.md:27`) and outside it (`review-plan.md:9`), as round 1 found. Say that the parked commit spells names, without saying how fully they were masked.
- Rule: none
- Inside a fix for an earlier round: no

**6. What the research-file check flags is half stated.** `task_plan.md:13`, `review-plan.md:10`.
"it flags a file for its prose words and its issue-headed sections; 'staleness' would misdescribe" does not hold. The script also flags a file whose verification date is too old or missing, and has since its first version. Its own header and the generated part of `CLAUDE.md` both say so. The flag column in the one README reads `words` or `none` only because no file there was stale. The reworded README lines report word and section readings, so their numbers and claims stand.
- Rule: code-check.md "A proxy is not the property"
- Inside a fix for an earlier round: no

**7. A figure is attributed to the wrong issue.** `task_plan.md:49`.
"#282's 54 at its count": #282's body holds no 54 and has never been edited. The 54 is in #293's batch text.
- Rule: none
- Inside a fix for an earlier round: no

**8. An unmeasured explanation is about to be published.** `pr_body.md:6`, `task_plan.md:24`.
"#282's 'about eleven' counted looser matches": nothing records how #282 counted. The plan review dropped the same kind of explanation for the 66 and 43 figures. Say only that #282 gave "about eleven" and the pattern finds 8.
- Rule: code-check.md "A guard's scope, escape hatches, and remedies"
- Inside a fix for an earlier round: no

## Private names in the unpushed commits

Clean. 1f20a2d8 and 34db135d add no private repository, script or store name in a message, an added line, a changed file name or the `planning/active` tree, and no bracket-masked form. The organisation's private repository names were also searched over every added line, the three messages and both bodies: none. The removed lines in 1f20a2d8's patch carry the old README wording, which is already public on `main`. The two commits replaced by the round 2 fold are on no branch.

## Verdicts, by line

H held (measured against the tree, git or GitHub). F*n* finding *n*. N no factual claim (heading, instruction, command, box). U past-session history that neither tree nor git records. R record of what an earlier round saw.

| text | lines: verdict |
|---|---|
| `CLAUDE.md` | 163, 165, 169: N. 167: H |
| eight READMEs, 10 changed lines | all H: numbers equal on each, the five code spans removed are two script or file names, each line reads alone |
| `findings.md` | 1, 3, 7, 11, 19, 21: N. 5, 9, 17, 23: H. 13: H as "by the plan's pattern" (see F1). 15: H, the hand-made red run U. 24: F2, F3 |
| `progress.md` | 1, 3, 9, 11, 13, 14, 16: N. 5: U. 6, 7, 8, 12: H. 19, 20: H for branch and sha. 21-65: N (resume instructions; the paths they name exist) |
| `review-plan.md` | 1, 6: U. 3, 4, 8, 9, 11, 14, 17-28: H. 10: F6. 12: F1. 13: H by the pattern, F1. 15: N (the repository it asks about is public) |
| `review-round1.md` | 1-8: U. 10, 21: N. 12-19: R, the 45dcf1b2 content confirmed. 23, 24: H by the pattern, F1. 25-27, 30, 32: H. 28: since reproduced, see F3 |
| `review-round2.md` | 1-8: U. 10, 21: N. 12, 13, 18, 19: R. 15, 16: F3. 23, 24: F1, F3. 25-28, 30, 32: H |
| `task_plan.md` | 1, 3, 9, 22, 25, 27, 30-47: N. 5, 7, 11, 15, 16, 19, 20, 26, 28, 29: H. 17: H (repository or checker; 9 lines with helpers). 13: F6. 14: F2. 18: F1. 24: F1, F8. 49: F1, F3, F7 |
| `pr_body.md` | 1, 8, 10, 13: H. 3, 4: N. 6: F8. 11, 15: F1 (the follow-up number is still a placeholder). 17: F5 |
| `followup.md` | 1: F4. 3, 6, 8, 10, 12: H. 5: F1. 7: F3 |
| commit messages | 45dcf1b2: N. 1f20a2d8: H. 34db135d: F3 |
