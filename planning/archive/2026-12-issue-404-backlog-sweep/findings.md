# Findings — Backlog sweep 2026-12-29 (#404)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What was read

- The four issues the file did not place (#332, #398, #399, #401): bodies in full, no comments on any.
- The 17 singles' own records, and the state of what each waits on.
- Moves 23 and 53's parked plans, on their branches: nothing built on origin when read (2026-12-29 18:28 UTC), and both with commits not yet pushed. The owner's four answers for move 53 are in its issue, dated the same day.
- The water temperature archive for 2026 at the baseline's 209 stations, days alone: 204 stations with readings, last day 2026-12-01; by the truth rule in `scripts/temp_fill_validate.R` (1 March to 30 November, no gap over two days) 154 have the whole season. No fit was made and nothing was scored.
- cd's daily air cube: it refuses 2026, saying the latest year appears about two months after it ends.
- The province's 2019 to 2021 archive: header dated 2023-06-09, 101,705,412 bytes, as the pin.

## The draft's claims, each with its source

| claim | source | verdict |
|---|---|---|
| 1,011,999 Fraser segments have a value; 631 million and 105 million rows | #398: 157,871,844 rows a period over 12 runs and 13 rows; `research/pcic_scenarios.md`: 1,012,101 segments less 102 | held |
| the schema asks for exactly one default row per segment, month and scenario, and names no RCP pathway or gridded source | crate 0.28.0's `segment_monthly` schema, `pick`, and the description's `scenario` and `source` lists | held |
| the schema already allows several periods and an `ensemble` forcing | the same schema, `period` and the description's `forcing` list | held |
| the loader refuses a second default row whatever its period | `R/wet_db_load.R:181-187`: grouped by id and month within a scenario | held |
| the reader stops on a second row, and where a scenario lacks a source | `R/wet_segment_monthly.R:180-181`, `:232-243`, `:269-273` | held |
| the source lookup is the daily reader's too | `wet_segment_sources(dataset)`, `R/wet_segment_monthly.R:102`, called for either timebase | held |
| the publish script empties its tree and writes the historical scenario alone | `scripts/discharge_publish.R:333`, `:336` | held |
| code lists the readers sit in | `scripts/air_publish_lib.R:30-31`, `scripts/segment_traits_lib.R:240`, `scripts/temp_flow_lib.R:182-183`, `scripts/temp_trait_candidates_lib.R:154-155` | held; the last is not in #398's body |
| `scripts/scenario_output.R` stops on a rebuilt gauge bundle | `scripts/scenario_output.R:116-117`, `so_hold_bundle()` | held |
| a refit rebuilds that bundle | batch 67's Touches, `inst/vignette-data/monthly_values.rds`; move 53's plan puts it in a second pull request | held |
| 16 whole runs, TaiESM1 without 14,577 coast outlets | `data/checks/scenario_basis_20260717.txt`, rule 4 | held |
| 13 hours or 1.5 hours a run | `research/pcic_channel_scale.md`, "Cost" | the first is transfer alone, from a reader with no pauses: 48,688 outlets at 37 a request are 1,316 requests, 3.7 hours more at 10 s; the second is the job's own estimate, untried on a CMIP6 run |
| an upload deletes live parts its build does not hold | `scripts/discharge_publish.R:149-157` | held |
| the routed lib stops unless one fwapg run is named | `scripts/pcic_routed_lib.R:18` | held; both flow tables source it |
| the scenario scripts name their references by release | `scripts/scenario_basis.R:134-135`, `scripts/scenario_output.R:57` | held: July's is asked for once the pin moves |
| a column added to a dataset reaches every part and every loaded table | `scripts/discharge_publish_lib.R:132-135`, `R/wet_db_load.R:140-145` | held |
| an hour a monthly build, 17 GiB a run | the fork's issue on the CMIP6 runs, read 2026-12-29 | held as quoted |
| the share's mend rebuilds the weights | the fork's issue on a segment's share: "Rebuild the weights and both monthly runs" | held; the crosswalk job's README says the weights are shared by every run, and one built on other weights is refused |
| 40 of 209 stations covered, 100 needed, 11 groups | #332's body; the floodplain repository's issue | held as quoted |

Search used on the organisation's open issues and pull requests: scenario CMIP5, air2stream; and the open lists of the fwapg fork, cd, crate, the floodplain repository and knowledge.

## Umbrellas to file

Each body is the head below, then what the umbrella printer gives for the move from `planning/backlog.md`.

### Move 55: "Backlog move 55: The Fraser's scenario flows published"

> **If we do it:** anyone can read mean flow for 2011–2040, 2041–2070 and 2070–2099 on every stream segment of the Fraser, beside the 1981–2010 normals. **If we never do:** those flows stay an unpublished build that only its own report describes.
>
> Order: `planning/backlog.md`, move 55. Run `/planning-init <this issue>`: one phase per batch, one PR.
>
> When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 55, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

### Move 56: "Backlog move 56: Scenario flows on the coast, Columbia and Peace"

> **If we do it:** scenario flows reach the coast, Columbia and Peace, and one map of change covers most of BC. **If we never do:** they stop at the Fraser's divide.
>
> Order: `planning/backlog.md`, move 56. Run `/planning-init <this issue>`: one phase per batch, one PR.
>
> (the split sentence, naming move 56)

## Member bodies to edit

Each edit adds or replaces a sentence in place, and nothing else in the body moves. The umbrella numbers are written in once filed.

- **#398**, under "Other trees' uploads", at the end: "All three are also in the code list of `scripts/temp_trait_candidates_lib.R`, whose report then stands as a record of the code before." And two new items in the same list: "**An upload deletes what its build does not hold.** `scripts/discharge_publish.R` removes every live part its manifest does not name, and builds the historical scenario alone. So in the published tree move 53's (#393) or move 54's (#394) upload would delete the scenario parts; under that answer this uploads after move 53, and every later build carries them." and "**The gauge bundle.** `scripts/scenario_output.R` holds it to the md5 rule 5's report names. The refit's first pull request moves the shipped release, by which the script finds its reference reports, so from then on it is run with `WET_HYDAT_RELEASE=20260717`. The second makes the bundle again, and from then on the script needs the bundle as rule 5 read it too, committed in the checkout it runs in, or an edit to read it from elsewhere." Question 7 becomes: "**Which row is the default,** one model's or the ensemble's, given one default per segment, month and scenario, and whether a row on a segment off its polygon's own line is published." A new question: "**The Fraser's edge:** which half takes the segments where the polygon's basin and the outlet's PCIC domain disagree, counted here from the stored crosswalk." And at the end of the body: "Carried by move 55 (#90001)."
- **#399**, at the end of "The build": "The count of segments where the two halves disagree, and which half takes them, are settled in #398. The runs are built after the fork's mend to a segment's share of local flow, which rebuilds the weights: a run built before it is built again. Carried by move 56 (#90002), which waits on moves 54 (#394) and 55 (#90001) and on the fork's runs." In "The owner's, before the first request", first line: "These are asked where the fork's runs are planned, before its first request, and not at move 56's gate." And in its question 1, "about 13 hours" becomes "about 13 hours of transfer, and about 4 more of pauses".
- **#401**, at the end of "Proposed solution": "**When it can start (read 2026-12-29).** 154 of the baseline's 209 stations have the whole 2026 season in the archive (1 March to 30 November, no gap over two days); the count read days and scored nothing. The air is what it waits on: cd's daily cube takes a year about two months after it ends, so 2026 is due around the end of February 2027. The rule can be registered before then, so that no 2026 score can have been seen."
- **The fwapg fork's issue on running the crosswalk job for the CMIP6 runs**, under "The work": "Build the runs after the mend to a segment's share of local flow, which rebuilds the weights; the fetched series are kept either way. Build no period after 1981–2010 until wet's stored form (its issue on publishing the Fraser's flows) settles whether the last one is 2070–2099 or 2071–2099. The wet package waits on these runs to publish scenario flows for the coast, Columbia and Peace."

## Frozen set

#14
#67
#76
#111
#113
#118
#124
#137
#140
#214
#215
#217
#223
#232
#239
#245
#246
#252
#330
#332
#334
#336
#387
#389
#393
#394
#398
#399
#401
#404

frozen: 2026-12-29T18:28:31Z b8fc19d0308f4298fa909fb2da47d1a0e85bcff5
since: 2026-12-29T18:28:31Z b8fc19d0308f4298fa909fb2da47d1a0e85bcff5
state: MOVE-STATE: move 23 (#239) claimed on 239-backlog-move-23-kriging-on-the-stream-ne
state: MOVE-STATE: move 53 (#393) claimed on 393-backlog-move-53-the-next-refit-of-the-wa
state: MOVE-STATE: move 54 (#394) unclaimed
state: MOVE-STATE: move 55 (#90001) new, no umbrella yet
state: MOVE-STATE: move 56 (#90002) new, no umbrella yet
