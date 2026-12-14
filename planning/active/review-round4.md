## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped), with "A guard's scope, escape hatches, and remedies" (its compression and termination paragraphs), "One fact derived twice", "The probe is broken before the world is" and "Written data outlives the fix" read closely; of the rules that stand alone, "Documentation Staleness". The other stand-alone headings and the Security and Spreadsheets sections were not read (no shape this diff uses).
- code-check-shell.md: no heading read (the diff is prose and adds no shell); 0 headings name a shape in the diff.
- code-check-r.md: no heading read (no R in the diff).
- code-check-spatial.md: no heading read (no spatial code in the diff).

## Round 3's fixes, checked against their sources

- PR #306 merged 2026-12-11T23:16:41Z. The last pass's backlog commit (e46b5fa2, written after its go) is 23:14:05Z, so the merge is after that pass's go. The last pass's `**Verified:**` paragraph records it ("PR #306 then merged during this pass's review", backlog.md:122-123). No other PR merged from 2026-12-11 on but #304 (13:36Z, which that paragraph places before the go) and #310 (2026-12-12T04:40Z). So "nothing merged since the last pass's go but PR #306, which that pass records, and its own pull request (PR #310)" holds in backlog.md:137, task_plan.md:38, findings.md:19 and the draft copy at findings.md:106. No copy of the old wording is left in `planning/backlog.md`, the four plan files, #313's body or #242's comments. The review round files keep it as their record.
- 81c639c0 is 2026-12-05T02:57Z and 14b698e1 is 2026-11-28T00:49Z (UTC). Every copy now reads 2026-12-05 and 2026-11-28: backlog.md:134, task_plan.md:22, :53 and :105, findings.md:21, :26 and :103, and #313's body. #242's release comment gives no tip date. `R/wet_temp_daily.R`'s last two commits are c8f515aa (#224, move 20's ordered read) and 81c639c0 (#269, move 31's clock table), as task_plan.md:53 says.
- Parser: `next` names #242. `free` names #242 and #313. There are 26 `CLASH` lines, and move 43 is `FREE` against every other open move. There are 52 open issues: the 50 frozen, plus #312 and #313.

## Findings

- **[severity: fragile]** planning/backlog.md:131, planning/active/findings.md:16 (and the draft copy at :100), planning/active/task_plan.md:30, planning/active/progress.md:3 and :10, planning/active/review-plan.md:6 date this pass's read, its Plan review and its park "2026-12-12". That is the committer's local date. In UTC all three happened on 2026-12-13. The plan session started after the in-flight claim on #311 (2026-12-13T02:21:45Z), and the baseline that holds the read's results is 364b5db9, at 2026-12-13T02:36:50Z. So the read and the park both fall between 02:21Z and 02:37Z on 2026-12-13.

  Round 3 found this class (local dates in a stored artifact) and fixed only the two commit dates. The new `**Verified:**` paragraph now mixes zones again. Its own date is local (2026-12-12), while "PR #250 merged on 2026-11-28" and "last changed on 2026-12-05" beside it are UTC.

  progress.md:10 shows the cost. It reads "parked 2026-12-12; resumed 2026-12-14". That is a two-day gap, but in either zone the resume came one day after the park: the park was 2026-12-13T02:36Z, and the resume session's first commit, 15599be2, was at 2026-12-14T02:44Z. The 2026-12-14 dates in progress.md:10, :14, :16 and :19 are UTC.

  The sweep's name, "Backlog sweep 2026-12-12" (#311's title, filed 2026-12-12T15:43Z, and the branch), is that date in both zones and can stay. Only the dates of the read, the review and the park are wrong. review-plan.md may be left as the plan review's record, like review-round2.md's count.

  No decision changes: the open count, the placement and the claim release all hold on either date.
  - **Rule:** none

What the mechanism still reaches beyond round 3's enumeration: the dates of this pass's own events. Round 3 checked the dates it restated about other artifacts (commits, merges, filings), and not the dates the pass gives its own steps.

index, diff and changed files read from file
