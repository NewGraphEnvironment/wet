# Code-check round 3 (#384)

## Checklist read

- `code-check.md`: the prose of all 14 H3s under "## Mechanisms" (the tail of "A proxy is not the property" and of "Verification that reads its own output" included), "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "Secrets in Committed Files": 17 of 39 H3 headings read, 22 not.
- `code-check-r.md` (138 headings), `code-check-shell.md` (77), `code-check-spatial.md` (103): index only, none read in full. The diff holds prose and no code, and no heading there names something it does.
- `code-check-python.md` (9 headings): index only, no Python in the diff.
- index, diff and changed files read from file (of `changed`, the new parts of `planning/backlog.md`; the rest searched).

## Findings

- **[severity: fragile]** planning/backlog.md, section 65, second paragraph ("13 hours of transfer one request at a time, or about 1.5 hours as the job fetches now"); the same words in #385's body, and the "#382's numbers" bullet of planning/active/findings.md ("13 hours at one request at a time; about 1.5 hours as fwapg's job fetches"). **This sentence was already changed once, by round 1's fix.** The sentence offers the two figures as one job run two ways, serial or three at once. They are two extrapolations from two different request sizes, and serial against parallel does not explain the gap: three at once can save at most a factor of 3, and the gap is almost 9.
  - 13 hours is the channel-scale pilot's pace scaled up. Its fetch log (`<data root>/logs/168/channel_scale_fetch.tsv`): 2,194 CMIP6 series in 311 answered requests, **at most 37 outlets each**, 798 MiB, 34.8 minutes, so 12.9 hours for 48,688 outlets. The source says "at that pace" (`research/pcic_channel_scale.md`, "Cost").
  - 1.5 hours is for fwapg's job, which asks for **up to 500 outlets a request** (`BATCH=500`), three at once. It is an estimate, not a run: PNWNAmet's 32-minute fetch times 3, from one 50-outlet request; fwapg's research says "roughly" and "None has been built".
  - The request size matters, on data fetched both ways: the pilot's PNWNAmet pace (247 series, 1.8 minutes) scales to 5.8 hours for the whole network, and the job fetched that whole network in 19 to 32 minutes, so at most about 1.6 hours of serial work.
  - So the job with its parallel fetch turned off would take at most about 3 x 1.5 = 4.5 hours a run, plus under half an hour of 10 s gaps, not 13. Over 18 runs that is about 3.5 days, where the sentence gives 10.
  - Why it matters: the next sentence sends "how it should read them" to the owner before the first request, and this is the price quoted for the polite answer, about three times too high. A plan could keep the parallel fetch, or drop runs, on that number.
  - A wording the sources support: "about 13 hours of transfer at the pilot's pace, in requests of at most 37 outlets one at a time; fwapg estimates roughly 1.5 hours for its job, in requests of up to 500 outlets three at once, so at most about 4.5 hours with the same requests one at a time". Change #385 and the findings.md bullet with it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (its "Compression runs both ways" paragraph: a condition dropped from the source, and a causal link the source does not make) ; code-check.md "One fact derived twice"

**The mechanism.** A figure is carried from its source without the condition it was measured under, and two figures with different conditions are then set side by side as if only one thing differed. Round 1 restored one condition (one request at a time) and took it for the whole difference; the request size, and that the second figure is an estimate, were still missing.

**Every place in the new text of planning/backlog.md it reaches**, each checked at its source:

| restated | condition at the source | verdict |
|---|---|---|
| 13 hours; about 1.5 hours | above | the finding |
| about 17 GiB each | 798 MiB for 2,194 series, scaled to 48,688; a size, so the request size does not move it | holds |
| up to 18 runs | 9 models by 2 pathways; TaiESM1's two stop the job | holds ("up to") |
| 720 files, 10.6 GiB, 12 runs | counted in the cache: 12 runs of 60 files, 10.61 GiB | holds |
| 2,136 files, about 31 GiB | 89 years x 2 variables x 12 runs; 31.5 GiB at the same size, which the text says | holds |
| at least 10 s apart, under the lock, by the transport in `scripts/scenario_basis_lib.R` | `paced_http_disk()`, `install_paced_transport()` | holds |
| more than 100 outlets with no series; TaiESM1 stops it | job line 304; rule 4: 14,605 for TaiESM1, 28 for every other run | holds |
| three batches at once, no pause, no lock | `xargs -P 3`; its one `sleep` is after a failed try | holds |
| the job's host refuses every agent | `research/pcic_hydrology.md`, "Access and robots.txt" | holds |
| six models, two pathways; nine models, TaiESM1 with nothing on the coast | the cache; rule 4 (14,577 missing, all coast) | holds |
| the loader's refusal, the reader's two stops, "every source it knows" | `wet_db_load()`'s `dup` check; `wet_segment_read()`'s `anyDuplicated` and `absent` stops, sources left out | holds |
| the schema: several periods, one default row, no RCP pathway, no gridded source | crate 0.27.0's `segment_monthly.yaml` | holds |
| 33 GB; the tree emptied; historical alone | 512 parts, 33.35 GB; `scripts/discharge_publish.R` lines 312 and 315 | holds |
| the code lists; PR #337's cache | `air_code_files`, `trait_code_files`; `tf_inputs_code` on the PR's branch | holds |
| 2070–2099 and 2041–2070 share a year | 2070 | holds |

## Also probed, no finding

- 40 issues open, 39 without #385; PRs #381 and #383 merged; PR #337 open, last updated 2026-12-15, sharing `CLAUDE.md` alone with batch 65's Touches line; move 50's branch holds planning files only.
- Section 65's paragraphs, Touches line and gate are in #385's body word for word. Every path on the Touches line not marked new exists; every one marked new does not.
- The new Moves and Order rows have as many columns as the rows beside them.
- The fwapg fork's open issues and PRs: none runs the CMIP6 runs through its job, and its question on routing on the FWA depends on gridded CMIP6 runoff as the text says; cd's exploration asks to share scenario names, periods and models; no open crate issue is on scenarios.
- Private text, over the diff's added lines and round 2's file: home paths, host names, private repository names, local addresses. None found, with a positive control.
