## Checklist read

- code-check-python.md: in full.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no section read; the diff is Markdown only.
- code-check.md: the prose of every H3 under Mechanisms (table rows skipped), "Documentation Staleness", "Secrets in Committed Files".
- The index headings were filtered by topic. The diff file equals `git diff ee38c4e1..HEAD`; its changes were read through the changed files and that diff, and `since_round3` was read whole.
- index, diff and changed files read from file

## Verdict

Clean. No claim is NOT HELD in a way that would mislead a reader, and no private fact is published by the unpushed commits or the two bodies.

## Findings

None.

## Enumeration

Set: **56 items**. 52 HELD, 0 NOT HELD, 2 not checkable, 2 instructions with no factual claim. Measured at HEAD 06afb002 against ee38c4e1; `git ls-remote` gives 45dcf1b2 for the branch.

| set | items | verdicts |
|---|---|---|
| (a) changes since round 3 | 15 | 15 HELD |
| (b) PR body | 14 | 13 HELD, 1 not checkable |
| (c) follow-up body | 9 | 9 HELD |
| (d) CLAUDE.md entry (3) and reworded README lines (10) | 13 | 11 HELD, 2 instructions |
| (e) commit messages in 45dcf1b2..HEAD (subjects and body sentences) | 5 | 4 HELD, 1 not checkable |

### (a) Changes since round 3

| sentence | verdict |
|---|---|
| findings.md, first new or changed error row, problem cell | HELD |
| same row, resolution ("corrected, found short again, then cut") | HELD: both sentences are gone from task_plan.md |
| findings.md, second row, problem cell | HELD |
| same row, resolution | HELD: floors stated in the PR body, the follow-up and the plan's measured section; the follow-up lists the other forms without counts |
| review-plan.md, the Gap G2 sentence with its new parenthesis | HELD: the check's own header lists an age flag |
| review-round2.md, third finding, sentence 1 (the old claim is false) | HELD |
| same, sentence 2 (whose the unmatched script names are) | HELD |
| same, sentence 3 | HELD for its fact; the rest is a recommendation |
| task_plan.md, one phrase on all three lines | HELD: all three carry it |
| task_plan.md, what the match is | HELD as the decision it records; the search's shortfall against those words is already recorded in findings.md |
| task_plan.md, Phase 1 measure box, changed sentence | HELD: 8 in 8, 123 in 69, #282's wording |
| task_plan.md measured section, sentence 1 | HELD as of ee38c4e1, which its heading dates |
| same, sentence 2 | HELD: 924 files, 123 in 69, 55 in 35, #293's 66 in 43 dated two days earlier; "did not reproduce" is session history |
| same, sentence 3 | HELD: 141 in 85, and 55 |
| same, sentence 4 (read as floors) | HELD |

### (b) PR body

| sentence | verdict |
|---|---|
| READMEs named a checker and its repository | HELD |
| each such line reworded, numbers and claim unchanged, CLAUDE.md says so | HELD |
| no code changes | HELD: Markdown only |
| what was searched for; #282's figure against 8 | HELD |
| table row, READMEs: 8 in 8 to 0 | HELD, recounted |
| table row, all files: 123 in 69 to 115 in 61 | HELD, recounted |
| the search misses forms outside the READMEs; floors | HELD; a search of the archive READMEs for the private repositories' names and script names, with and without extension, found nothing left |
| 10 lines in 8 files | HELD |
| the issue 145 README named a second private repository, reworded | HELD |
| numbers and remaining code spans equal on each changed line | HELD, compared by script on all 10 |
| what stays, by the decision on #293 | HELD |
| filed as FOLLOWUP | not checkable: placeholder |
| the parked commit spells private names | HELD |
| later commits remove them, history keeps them | HELD |

### (c) Follow-up body

| sentence | verdict |
|---|---|
| move 36 reworded the READMEs that named the checker or repository | HELD |
| other mentions stay, mostly in working and review records | HELD |
| the remainder, split from move 36, in no move | HELD |
| counted 2026-12-06 by a search that misses forms; floors | HELD |
| bullet 1, 115 in 61 | HELD; every matched name belongs to that repository |
| bullet 2, 141 in 85 local paths | HELD as a floor |
| also seen and not counted | HELD, including "in some READMEs too" |
| backlog.md and one hand-written CLAUDE.md line also name the repository | HELD: no other tracked file outside planning/archive and planning/active does, above the generated part |
| what to decide first | HELD for its one fact (history keeps the old wording) |

### (d) CLAUDE.md entry and README lines

- Rule sentence and "How to apply": instructions.
- "Why": HELD (the repository is public, planning/ is tracked, #293's answered subsection is dated 2026-12-07).
- The 10 reworded lines (issues 101, 107, 110, 145 three lines, 75, 188, and the two 189 archives): HELD, each with its numbers and claim kept.

### (e) Commit messages

| commit and item | verdict |
|---|---|
| 1f20a2d8 subject | HELD |
| 1f20a2d8, reword and CLAUDE.md sentence | HELD |
| 1f20a2d8, pattern kept outside the repo | HELD: its planning/active tree holds none |
| 06afb002 subject | HELD |
| 06afb002 body | not checkable in part: the cuts and the floors show against 1f20a2d8; the "drop" clause refers to a version no commit on the branch holds |

## Private names in 45dcf1b2..HEAD

Clean for 1f20a2d8 and 06afb002.

- Searched: both messages, every added line, every file under `planning/active/` at each commit, and both bodies, for the private names this move is about (bare substring, any case), every private repository name the organisation's listing returns, and the script names of the two private repositories this move touches. No hit.
- No count or size describing a private resource: the counts in these files are of lines and files in this repository.
- 1f20a2d8's patch removes lines that spell names. They are the parked baseline's, already pushed, and the old README wording, already on `main`.
