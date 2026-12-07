# Task: Backlog move 35: Mean annual discharge on link's minimal network (#292)

**If we do it:** habitat thresholds tuned on link's minimal network are tuned on wet's discharge, the discharge link's tuned bundle classifies on, so a tuned floor carries no change of discharge source between tuning and use. **If we never do:** the tuning keeps reading fwapg's discharge on the minimal network, and the nine Skeena watershed groups fwapg leaves empty stay out of any tuning on flow.

One member, #279 (batch 42): make wet's mean annual discharge readable on link's minimal network's segments. One phase, one PR.

## Decided at the gate

No plan gate in this pane: dispatched by the coordinator, parked for the coordinator's plan gate (2026-12-06), after a Plan review (`review-plan.md`, 17 findings, all folded or answered below). The draft takes the recommended answer to the open decision; the build reads the owner's answers first (the issue body's last `### Answered at the plan gate`) and rewrites the phase where an answer differs.

What the exploration and the review found, which shaped the draft:

- **The join is exact by construction, and the proof is fresh's code.** fresh's `frs_break_apply()` (`R/frs_break.R`, origin/main: "This preserves linear_feature_id (FWA provenance) from parent") only splits a parent FWA row and carries its `linear_feature_id`, so every segment of any network fresh cuts from the FWA, full or minimal, `cut-min` or `cut-min-2`, lies inside one FWA line and carries its key. link's `research/minimal_network.md` ("Parent attributes") states the same in one sentence it does not measure; it is corroboration, not the proof (review finding 1).
- **link already joins on that key.** `R/lnk_discharge.R` (`.lnk_discharge_sources()`) reads wet's annual pick as `nullif(q_m3s, 0) AS mad_m3s ... WHERE scenario = 'historical' AND month = 0 AND pick` and joins it to the stream table by `linear_feature_id`. Its main-stem fill runs over FWA lines, so per FWA line it is the same on either network, in groups where the bundle's classification reads discharge (`.lnk_discharge_fill_applied()`).
- **The join is exact; the coverage is partial** (review finding 2). `research/water_balance_method.md`: of 4,907,441 FWA segments, 369,217 have no lut row (mostly edge types 1400/1450, also 50,280 side channels of type 1100), so neither source has a value; the annual pick has 4,532,843 rows in both the live and the blended build (`research/discharge_publish.md`).
- **The consumer's own blocker is in link, not wet** (review finding 7). knowledge's open retune names a link run on wet's discharge on the minimal network with the main-stem fill as its first task. No link bundle does that: `default_minimal` sets no `discharge_source` or `discharge_fill` (it inherits `default`'s fwapg, unfilled); only `default_tuned` and `default_mad` read wet with the fill, both on the full network. No open link issue covers it (search 2026-12-06).
- **wet's readers already take the key**, and the "Postgres" section of `research/discharge_publish.md` already gives the annual-pick SQL keyed on `linear_feature_id`. The new text extends that section rather than repeating it (review finding 10). For a whole network, `wet_db_load(months = 0, pick_only = TRUE)` and a SQL join, not `wet_segment_monthly()`, which reads nearly the whole tree for many IDs with no group named (finding 11).
- **Move 28 has merged (PR #288); its upload is owed (#263).** The blended build moves the month-0 `pick` at 10,656 segments and annual runoff at 80.4 % of watersheds. A tuning on the live build picks floors on values link stops reading after the upload, so the section says which build a reader took (`discharge.wet_load`) and that a tuning on the live build is rerun after the upload (finding 6).
- **The main-stem fill is kept in link** (decided in the plan, finding 9: describing it here would copy link's rule into wet and drift; knowledge's retune already names link's fill). The section says the fill comes from a link run whose bundle sets `discharge_fill: true`, recorded as `q-wet-fill`, and that wet's own rows hold no value on those lines.
- **#279 closes only on the owner's word** (the move's body: it was asked for at a plan gate in link). The PR body says `Closes #292` and does not close #279.

## Open decisions

1. **Where the join lives** (the owner's: option b adds stored data).
   - (a, recommended) A documented join, extending `research/discharge_publish.md`'s "Postgres" section, with a check script and its report as the producer. No new stored data, nothing waits on the upload, and it serves the full network, the minimal network and any later cut alike.
   - (b) A published table keyed to the minimal network's segments: a new dataset ID, crate schema, manifest and receipt keyed to link's segment ids, which are stable only while the cut token and its inputs are unchanged (`cut-min` was retired at link 0.93.0 for `cut-min-2`), so the table follows every minimal rebuild; it reads the uploaded build, so it waits on move 28's upload. More than one PR: the build files it as its own issue naming move 35 and carries only (a) here.
   - (c) Nothing in wet: #279 is answered by a comment pointing at link's join, and the PR is the archive alone.
2. **The link bundle knowledge's retune needs** (the owner's: scope in another repo). A minimal-network bundle that sets `discharge_source: wet` and `discharge_fill: true` does not exist in link and no open issue asks for one.
   - (a, recommended) File it in link as its own issue (what it is, why: knowledge's retune reads it), named in the comment to knowledge.
   - (b) Leave it to knowledge's retune to ask for; the comment to knowledge names the gap only.

## Phase 1: wet's mean annual discharge on any network cut from the FWA, by its FWA key (batch 42, #279)

- [ ] Before building: bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 292 292-backlog-move-35-mean-annual-discharge-on --batch 42 (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing: write the line under `## Open decisions` and stop.
- [ ] Read the owner's answers in #292's body (`### Answered at the plan gate`), move them under "Decided at the gate", and rewrite this phase where an answer is not the recommended one (1b: file the table as its own issue naming move 35 and build (a) here; 1c: no file, a comment on #279 and the archive).
- [ ] Find the releases the section cites, each by `git log -S '<string>' origin/main` then `git tag --contains <sha>` in that repo: the fresh release whose `R/frs_break.R` carries "preserves linear_feature_id (FWA provenance)", and the link release holding `q-wet-fill` in `inst/extdata/vocabulary.csv` and `discharge_fill` in `R/lnk_discharge.R`; record each in `findings.md`.
- [ ] Write `scripts/discharge_network_join.R` → `data/checks/discharge_network_join_<release>.txt` (connects through the `WET_PG*` env vars; no host in the script or report; deterministic, every query ordered on a unique key). Part 1, against wet's loaded table and the FWA, always run: the loaded build (`discharge.wet_load`: manifest, `built`, `wet_commit`); annual-pick rows, which must be 4,532,843 and unique on `linear_feature_id`, else the script stops; the zeros split by `source`; FWA lines of `fwa_stream_networks_sp` with no pick row, by edge type. Part 2, when `WET_MINIMAL_SCHEMA` names a schema holding link's minimal `streams` table: its link commit and cut token from the run log, rows, rows with NULL `linear_feature_id`, rows with a pick row and with a 0, per watershed group, and containment by both ends on the same blue line (segment downstream measure ≥ its FWA line's − 0.001, upstream ≤ the line's next segment's downstream measure + 0.001, same `blue_line_key`). Without it, part 2 prints "not run: no minimal build named", and the section rests on fresh's code alone.
- [ ] Run it where wet's segment table is loaded (and part 2 where a database holds link's minimal build); commit the report.
- [ ] Extend `research/discharge_publish.md`'s "Postgres" with a dated subsection, "On a network cut from the FWA (link's minimal network)": the join is the existing query by `linear_feature_id`; why it is exact, citing fresh's code at its release (link's sentence as corroboration); coverage partial, the no-row lines by edge type from the report; the zeros worded from the report's split by source; the fill from a link run whose bundle sets `discharge_fill: true` (`q-wet-fill` at its release), applied only in groups whose classification reads discharge, with wet's rows holding no value on those lines; which build a reader took (`discharge.wet_load`), and that a tuning on the live build is rerun after the blended build uploads; for a whole network, `wet_db_load(months = 0, pick_only = TRUE)` and a SQL join, `wet_segment_monthly()` for a few segments or one named group. Extend the header's `**Verified:**`, `**Issues:**` (#279, #292) and `**Produced by:**` (the script and its report).
- [ ] Every sentence of the new subsection held to the code or the report line it states (`R/wet_segment_monthly.R`, `R/wet_db_load.R`, fresh's `R/frs_break.R` and link's `R/lnk_discharge.R` at the cited releases, the new report, `research/water_balance_method.md`), listed in `findings.md`; no count the subsection does not source.
- [ ] Open decision 2 as answered: under (a), file the link issue (in words in these notes; its number only in the comment to knowledge).
- [ ] Add the script and its report to `CLAUDE.md`'s Scripts list, one line.

## Owed at the end (reported, done after merge)

- [ ] Mark #279 done by hand once the owner says so (it was asked for at a plan gate in link, so its closing is the owner's), and edit its body to link the merged subsection.
- [ ] Comment on knowledge's retune issue (the open retune of its published flow thresholds on wet's discharge on the minimal network): a link to the merged subsection, the link bundle it needs (decision 2), and that a tuning on the live build is rerun after the blended build uploads.

## Validation

- [ ] Tests pass (`devtools::test()` once on the branch; the script adds no package code)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion; the PR body says `Closes #292` and leaves #279 open

How each change is proved: the report's part 1 stops unless the annual pick is 4,532,843 rows unique on `linear_feature_id` and names the loaded build; part 2 counts the minimal network's coverage and containment where its build is reachable; each sentence of the subsection is held to the code line or report line it states, listed in `findings.md`.
