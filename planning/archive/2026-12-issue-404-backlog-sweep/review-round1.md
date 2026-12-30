## Checklist read

- index: every heading; the first sentences as `CLAUDE.md` prints them, except for the rules it leaves out, whose headings alone were read
- `code-check-python.md`: in full (11 headings)
- `code-check.md`: the prose of every H3 under "Mechanisms", table rows and evidence blocks skipped; "Documentation Staleness"; "An assertion that matches an interpolated value cannot see the claim around it"; the other rules that stand alone not read
- `code-check-r.md` (142 headings), `code-check-shell.md` (79), `code-check-spatial.md` (103): no section read; the diff adds one Python script and prose, and uses no R, shell or spatial call

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:1950-1952 — the bullet dates the need for `WET_HYDAT_RELEASE=20260717` to the refit's second pull request ("From then on it needs …"; "Building before the bundle moves avoids it"). It starts at the first. `scripts/scenario_output.R:39-42` names its three reference reports by `wb_release()`, whose default is `wb_shipped_release`, and move 53's plan on its branch moves that pin in its first pull request, with the scenario scripts staying on July's record. Between the two pull requests, a session that builds "before the bundle moves" without the setting looks for a `scenario_basis_<new release>.txt` that will not exist, and stops. The setting is needed from the first pull request, the older bundle from the second.
  - The remedy for the bundle is also incomplete. `scripts/scenario_output.R:43-45` refuses uncommitted changes under `inst/vignette-data`, so putting the older bundle in place from the commit that holds it stops the run. It has to be read from another path (an edit to the script) or run in a checkout where that bundle is the committed one.
  - Copies of the same sentence: `planning/active/backlog_edits.py:69-70`, the draft edit of #398 at `planning/active/findings.md:70`, and the filed bodies of #398 ("The gauge bundle") and #406.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/backlog.md:1987 — "Are side channels' rows published (12,248 segments, each carrying its main channel's flow)?" is false for 776 of them. The report's count is segments off their polygon's own line, which is wider than side channels. In fwapg, 776 of the 12,248 have a polygon with another watershed code, so they carry a different stream's flow; 707 of those 776 are on their stream's own main blue line, not a side channel. This is a gate question about stored data, so the owner would be answering for rows the question misdescribes. `research/pcic_scenarios.md:102` has it right: "off their polygon's own line and carry that line's flow".
  - Copies: `planning/active/backlog_edits.py:105` and the body of #406. #398's item 7 has the right set but glosses it as "a side channel".
  - **Rule:** code-check.md "A proxy is not the property"

## Checked

130 sentences and fragments, split by script from the added text of `planning/backlog.md`: 127 held, 3 false (the first finding is two of them). Not measured again: the 154 stations with a whole 2026 season, taken from the branch's own record, and the organisation-wide issue search. The published schema was read at crate's tag v0.28.0.

- Every path on the two Touches lines exists at `origin/main` or is written as "a new".
- `backlog_edits.py` over `origin/main`'s file, with the two stand-ins replaced, is byte-identical to `planning/backlog.md`. A second run on either form refuses and writes nothing. No bug found in it.
- The bodies of #406 and #407 hold every line of batch sections 69 and 70.
- The file and line references in `findings.md`'s claims table point at what they say.
- Private text: the diff was searched for home paths, host names and private repositories' names; none found.
