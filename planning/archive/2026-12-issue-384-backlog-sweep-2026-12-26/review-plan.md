# Plan review — Backlog sweep 2026-12-26, #384

Blockers raised: 0
Owner forks: 0

One Plan agent read the plan, the patch, the umbrella body and the code they name (2026-12-26). Eleven findings, each probed before it was folded. Choices that are the owner's belong to move 51's own plan gate, so they went into batch 65's gate list and none is open here.

1. **Ordering: the boundary check contradicted "the Fraser first".** Confirmed: it needs both products. Folded: measured before the second of the two is published, and a Fraser published alone says so.
2. **Gap: a crate release comes first in either half.** Confirmed in crate 0.27.0's `segment_monthly` schema (one `pick` per segment, month and scenario; two sources; no RCP pathway). Folded, and "wet's alone" became "needs nothing from fwapg".
3. **Gap: the gate lacked the source name, the form of the change and how fwapg's job reads PCIC; the Order row lacked the upload.** Confirmed (`wet_segment_sources()` knows two sources; the job reads a host whose robots.txt refuses every agent). Folded into the section, the Order row and the umbrella.
4. **Gap: `scripts/discharge_publish_own.R` missing from Touches.** Confirmed: the discharge build stops on a changed script it does not list. Folded.
5. **Gap: the "new partitions" branch was too short.** Confirmed: one forcing per source, the local tree emptied at each build, `scenario=historical` written in, the digest over every part. Folded, two files and the digest's readers added.
6. **Assumption: a new dataset was taken for a new tree.** Confirmed: one manifest per variable, network and version. Folded: the gate has three choices.
7. **Ordering: the wait on move 50 is real, its reason was wrong.** Confirmed: move 49 settled the area and the column's name. Folded: the depth-of-runoff answer, the flow tables' column and the code.
8. **Ordering: `open` is right unless everything is built at once.** Folded into the gate. Declined: filing the fwapg issue in this sweep; the owner's answer on how that job reads PCIC comes first, at move 51's gate.
9. **Scope: `scripts/scenario_basis_lib.R` was listed with no edit.** Confirmed: only its transport is used. Dropped from Touches.
10. **Gap: the example manifest is built from the shared test tree.** Confirmed. Folded, conditional. Declined: `README.md`, which the plan may add once it knows what is published.
11. **Acceptance: four over-claimed or stale sentences.** Confirmed: the transfer cost's source, "would replace", what the loader refuses for several models, and move 50's state. Folded.

Checked by the review and found true: the counts, the cache, the lanes, the pull request overlaps, the ranking, 0 closures, and that no text names anything private.

## Files the plan names

```
planning/backlog.md
planning/active/findings.md
```
