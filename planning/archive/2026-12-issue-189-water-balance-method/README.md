## Outcome

`research/water_balance_method.md` now reads as what is true of the open water balance as it ships (#261, the last member of backlog move 12). Section 0 is arranged by subject, in #261's order: inputs, stations, the choices the paper leaves open, the annual AET and the rule that re-decides it at each release, the gate, pooled zones, the monthly shares, the daily shape, the shipped fit's skill, accepting the next refit, routed PCIC against the balance and the segment pick, the dry interior as one verdict, reproducing #15 and #18, what it says about the BC Water Tools, and follow-ups. Every kept number was read again against the shipped fit's tracked reports; history moved verbatim to the READMEs of the 13 issues it came from (#11, #15, #16, #18, #39, #43, #58, #70, #81, #89, #102, #103, #163), each only what that README lacked. Sections 1–7, the paper read against the build, keep their numbering and carry their own 2026-10-14 date.

What we learned: the file's stale numbers were present-tense figures carried over from an earlier fit or build under a later **Verified:** date, as in the four files PR #262 did. The one that mattered most was the nested AET selection: the file said 32.5 % (and the BC Water Tools verdict built on the 2025-10-14 fit's 32 %), while the shipped report has read 30.7 % since #47's gate. The change that moved a report updated its own subsection and left the summary, status line and verdicts that quoted it.

## Measurement

| | before | after |
|---|---|---|
| prose words (the research-file size and section check's count) | 16,210 | 13,544 |
| issue-headed sections | 16 | 2 |
| Verified | 2026-11-13 | 2026-12-03 |
| flags | words, sections | words |

Numbers that disagreed with their source, all ours (a subsection updated, its quotes elsewhere not; full table in `findings.md`): the nested selection and "`cfu` alone" 32.5 % for 30.7 % in the 2026-07-17 subsections; "`cfu` is the only variant kept by the override" (retired by #47); the Stations list's 309/290/93 folds/218/72 for 336/315/94/238/77, and the Choices list's OLS shares, both unlabelled present tense; "the monthly shares still use CGIAR's monthly AET" (the donor shares use no AET); the BC Water Tools verdict on the 2025-10-14 fit's 33/38 and 28/31/32 % (33/37 and 28/31 % on the shipped fit); "Our release comparison (#5)" (#5 closed; scoring their values is #245). Figures under a heading that named their fit or issue (the #11 table, #15's and #18's) were dated, not wrong: they moved with their heading. Two read to fewer digits than the report gives, now quoted in full: MAP ratio 1.035, GUIC 72.7 %.

On the 3,000-word line and the revise-in-place rule #181 tests: section 0 is 9,919 prose words after the pass and sections 1–7 3,374 (the header 251), so the file stays over the line. What is left in section 0 is registered rules' text, their verdicts and disclosed limits, and current facts with no history left to move; dropping any of it would lose a verdict #261 says to keep. The rule's other threshold did its job: issue-headed sections fell from 16 to 2. A note that records several pre-registered decisions will exceed 3,000 words without being a log, so the words flag on such a file reads "check", not "consolidate".

## Evidence

`findings.md` (destination map, ledger of every old paragraph, claim-by-source table, citers, follow-ups, numbers_check result); `numbers_check.py` (copied unchanged from the PR #262 archive; run from the repo root); `review-plan.md`, `review-round1.md` to `review-round5.md`, `review-verdict.md`. `/code-check branch` ran 5 rounds and fixed 16 findings; it ended on round 4's enumeration of section 0's 225 numeric lines, each against its opened source, with round 5 checking the lines changed since. Two sentences found short twice were cut, not reworded (line 11's run equivalence and the `aet_winner.txt` reader count; `findings.md`, last section). The review's lesson matches the rewrite's: rounds 1–3 found figures whose Table 1 source had been written from where the figure was believed to come from, not from the opened source, and only the enumeration that opened every source ended it. Nothing was rerun; no file outside `research/` and `planning/` changed.

## Owed

- Check that the merge ticked move 12 in `planning/backlog.md` (this PR closes its umbrella and its one member)

Closed by: the pull request for branch `189-backlog-move-12-research-files-around-th` (closes #189 and #261; relates to #181)
