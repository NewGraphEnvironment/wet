# Task: Backlog move 26: A newer provincial pin, Hakai's other watersheds, and a HYDAT gauge continued at its site (#242)

**If we do it:** the provincial record is read from a current copy, Hakai's other four watersheds are stations of their own, and a HYDAT gauge whose record stopped, at a site a provincial station now measures, carries its record into recent years, so a departure there is read from the gauge's own baseline. **If we never do:** the province's revised 2021 months and the months since the pinned copy stay unread, four central-coast records stay unread, and the two records at a shared site stay separate.

This plan is the move's second pull request: **batch 30**, #227 (continue a HYDAT gauge's record with the provincial station at its site) and #277 (the live Buck Creek test fails when real-time adds nothing past the provisional archive). Batch 29's #233 shipped in PR #250 and is closed; #232 waits on the province and is a single in `planning/backlog.md`. Neither is in this plan.

## Decided at the gate

The owner's, 2026-11-26, at a plan gate for this move, and confirmed at the resume on 2026-11-27 (quoted from #242's body; decisions 3 and 4 were #233's and #232's and are done or waiting):

1. **How a caller reads the joined record (#227).** `wet_station_daily()` returns the provincial days after the HYDAT gauge's last federal day under the HYDAT number. Those days keep `source = "bcenv"` and the provincial `status` (`"provisional"` or `"unchecked"`, never `"approved"`). The provincial station is still listed and read under its own number, and `wet_station_list()` gains a column naming the HYDAT gauge each station continues.
2. **The same-flow check (#227).** A rule registered before any value is read. Each record's monthly flow is taken as a ratio to the nearest natural HYDAT gauge whose record spans both eras. A pair joins only where the provincial years' median ratio lies inside the range of the HYDAT years' yearly medians. A pair that fails stays unjoined, with the reason reported. (Neither pair overlaps in time, so no direct comparison exists.)

"Batch 30 builds in its own PR after this one" (the owner, 2026-11-27): this is that PR.

The member check at planning (2026-12-13) read #233 closed (left out, done in PR #250) and #227 and #277 free.

### Decided in the plan (mechanism)

- **The join is a shipped table, not a new registry column.** `scripts/station_hydat_join.R` writes `inst/extdata/station_sources/hydat_join_<snapshot>.csv`, read by an internal `wet_hydat_joins()`. Adding a column to `bcenv_20261028_hydat.csv` would change that registry's md5, which `regulation_20261028.csv` records, and so would mean a regulation rerun that needs the WFS snapshot cache. A separate table leaves both shipped files as they are.
- **The join needs both `"hydat"` and `"bcenv"` in `sources`.** The cut is the last day the federal sources (HYDAT, provisional, real-time) gave that HYDAT station in this call, taken from the whole records read, as the federal chain's cuts are; the `from`/`to` window trims only the result. A call without `"hydat"` reads no federal record to continue, so it joins nothing. This keeps "after the last federal day" exact if HYDAT ever republishes years at either site.
- **The new `wet_station_list()` column is named `continues_hydat`.** It holds the HYDAT number a provincial station's days continue under, and `NA` otherwise. It is not the registries' `continues`: a registry row that continues another station returns nothing under its own number, while a joined provincial station still reads under its own number and also under the HYDAT number. The gate may rename it. (Plan review, finding 10.)
- **How a call with only HYDAT numbers reaches the provincial reader** (plan review, finding 3). Today `"bcenv"` runs only for non-HYDAT numbers. The join table is read only when `"hydat"` and `"bcenv"` are both in `sources`, through `wet_station_sources_path()`. The registry and the reader are opened only when an asked number is joined. No table for the snapshot means no joins, with no error and no warning. One `wet_bcenv_daily()` call covers the asked provincial numbers and the joined ones. The join runs inside `wet_daily_try("bcenv", ...)` (a machine without the snapshot's cache warns and still returns the HYDAT days), after real-time and before the duplicate check.
- **Only a station with at least one federal row in this call is joined** (plan review, finding 4). `wet_daily_after()` lets every row through for a station with no earlier rows, so the join does not reuse it as is. A failed HYDAT read, or a HYDAT file that lacks the station, gives no join, never the whole provincial record under the HYDAT number.
- **A stale table is a registry conflict, checked only for a joined number** (plan review, finding 5). The table records the provincial registry's md5, the provincial days key (`wet_bcenv_days_key()`, as the Tool and Hakai registries' `bcenv_days` do), the regulation file's md5, each HYDAT gauge's last HYDAT day and the rule's registering commit. A mismatch raises `wet_registry_conflict`, which `wet_daily_try()` re-raises, and only when an asked number is in the table, so a call on an unjoined gauge never pays for a stale table.
- **The join returns only the provincial station's own days**, never a Water Tool or Hakai continuation of it (neither continues 08JC0002 or 08NH0001 today; plan review, finding 12).
- **The live real-time probe tells "the feed holds nothing" from a fault by ECCC's own message** (plan review, findings 1 and 2; Phase 1).
- **The gap between the two eras is warned about, as any seam gap is.** HYDAT ends in 2007 (08JC017) and 2015 (08NJ168), and the provincial years start in 2016. `wet_daily_gaps()` already warns about a seam gap that overlaps `from`–`to`, and the join adds no exception.
- **No tracked report moves** (plan review, finding 9, checked 2026-12-13). Every script that reads these gauges' eras passes `sources = "hydat"` (`scripts/departure_donors.R`, `scripts/departure_site.R`, `scripts/departure_pcic.R`, `scripts/wb_shape_daily.R`). `scripts/departure_donors.R` reads the outside-HYDAT stations with `c("bcenv", "bcwatertool")`, which has no `"hydat"`. The default-sources callers (`scripts/station_departure.R`, `data-raw/station_vignette_data.R`, `vignettes/flow-departure-normal.Rmd`) read 08EE013 and 08EE003 only. Phase 4 re-checks this, and `research/station_sources.md` records it.

## Open decisions

1. Which pairs the join covers (#227's scope).
   a. Only the pairs #227 measured: a natural provincial station at a HYDAT site whose HYDAT gauge is natural, holds a 1981–2010 baseline and stopped before the provincial record began. That is 08JC0002 continuing 08JC017 and 08NH0001 continuing 08NJ168 (recommended: the baseline is what the join is for, and the script asserts it finds exactly these two).
   b. Every provincial station at a HYDAT site whose record begins after the HYDAT gauge's last day, whatever the baseline or regulation, each still held to the same-flow rule.
2. The same-flow rule's minimums, fixed in the rule file before any value is read.
   a. A month counts where both records hold every day of it, the provincial station's `"unchecked"` days included (they are 66.3 % of provincial days). A year's value is the median of its monthly ratios, compared over the same calendar months in both eras: only months complete in at least one year of each era. A year counts with at least 3 such months. "The provincial years' median ratio" is the median of the provincial years' values. A reference "spans both eras" with at least 3 counted years in the HYDAT gauge's era and 3 in the provincial station's. A pair with fewer counted years stays unjoined, the reason reported (recommended; note that 08JC0002 has at most three full calendar years, 2017–2019, so three leaves it no slack).
   b. The same, with `"unchecked"` provincial days left out.
   c. Other values the owner names: which months, which median, which days, which minimums.
3. Whether the departure scripts read the joined record (plan review, finding 9).
   a. Not in this PR. File an issue naming move 26 for `scripts/departure_site.R` and `scripts/departure_donors.R` to read the joined gauges, which must not count 08NH0001 twice (once on its own, once under 08NJ168). The issue's payoff, a departure read from the gauge's own baseline, waits on it (recommended: no tracked report moves here).
   b. Not at all: callers who want the joined record ask for it.

## Phase 1: the live chaining test (#277)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 242 242-backlog-move-26-a-newer-provincial-pin-h --batch 30` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing: write the line under `## Open decisions` and stop.
- [ ] A test helper, `expect_chained(d, held = NULL)` (in `tests/testthat/test-wet_station_daily.R`, or a helper file if a second test file needs it). Per station: the sources appear in chain order, each source starts after the one before it ends, and no station-day is repeated. With `held` (each source's own days, as a stand-in or a probe gives them), a source has also skipped days when its first returned day is not the first day it holds after the one before it ends. The issue asks only "starts after"; the reader allows a seam gap and warns about it, so plain adjacency would turn a legitimate gap red (plan review, finding 2).
- [ ] An offline test on stand-in sources (`local_hydat()` for HYDAT, mocked `wet_provisional_daily()` and `wet_realtime_daily()`): `expect_chained(d, held)` passes on a whole chain. `expect_failure()` holds on a hand-built frame that repeats a day and on one that skips a held day at a seam; `wet_station_daily()` refuses a repeat itself, so the repeating chain is a hand-built frame. Restore the bug in the helper (each half of its check removed in turn: the matching expectation goes red) and in the reader: `wet_daily_after()` with `>=` hits the duplicate refusal, and with `> cut + 1` the whole-chain test goes red.
- [ ] The live test, "live: Buck Creek runs from HYDAT through provisional to real-time" (now at line 281; the issue cites line 291 from an earlier copy). `realtime_ws()` (tidyhydat 1.0.1) stops with "No data exists for this station query" on an empty result, and the reader turns that into a `source "realtime" skipped` warning (plan review, finding 1):
  - capture the warnings of `wet_station_daily("08EE013", h, from = "2024-01-01")`. Only a real-time skip whose text holds "No data exists for this station query" is allowed; any other `skipped` warning fails;
  - assert `expect_chained()` on order and repeats before any `skip()`;
  - where no `"realtime"` row came back, probe the feed as `wet_realtime_daily()` reads it (`parameters = 6`, from the last day held + 1 to `Sys.Date() - 1`, NA values dropped, UTC dates) inside `tryCatch()`. That exact message skips the real-time and `max(d$date)` expectations, with a reason naming the last day held. Any other error fails, and days returned fail as a chaining fault. Where real-time rows came back, check them against the probe for skipped days.
- [ ] Run the live test once and record the outcome in `progress.md`: passing, or skipped with its reason.

## Phase 2: register the same-flow rule (#227), before any value is read

- [ ] Before building: the member re-check as in Phase 1 (`--batch 30`), stopping the same way.
- [ ] Write the owner's answers to the open decisions above into this plan, from the issue body's last `### Answered at the plan gate` subsection, before writing the rule.
- [ ] `scripts/station_hydat_join_rule.R`, modelled on `scripts/station_regulation_rule.R`'s header and functions. It defines the candidate pairs (Open decision 1; provincial stations only, under either option): a 1981–2010 baseline means the gauge is in `wet_station_select(hydat, 1981:2010, min_years = 10)`; "stopped before" means HYDAT's last day is before the registry's `first`; natural means natural in `regulation_20261028.csv`. It defines the reference: the BC gauges `REGULATED = 0` (as `wet_station_select()` reads them), the pair's own gauge excluded, searched nearest first by BC Albers distance (`albers()` in `scripts/station_sources_lib.R`, as `hydat_match()` measures), the first that spans both eras taken, ties broken by station number. The reference uses HYDAT's approved days only, so provincial years past its last HYDAT year are not counted, and the report says so (08NH0001 runs to 2026-10-19). Years are calendar years. It also defines the monthly ratio and a year's value (Open decision 2), and the verdict function `hj_verdict()`. The header carries a "what was seen before this was registered" paragraph: the donor test already read both provincial records against nearby HYDAT gauges (slopes 0.73 for 08JC0002 and 1.39 for 08NH0001, `data/checks/departure_donors_20260717_20261028.txt`, section 4), and #227 measured the pairs (plan review, finding 7). The verdict joins a pair only where the median of the provincial years' values lies inside the range (minimum to maximum) of the HYDAT years' yearly medians, and otherwise returns not joined with its reason (outside the range, too few years, no reference).
- [ ] `tests/testthat/test-station_hydat_join_rule.R` (skipped where `scripts/` is absent, as `tests/testthat/test-station_regulation_rule.R` is) tests `hj_verdict()` on made-up series: inside the range joins, outside does not, too few counted years does not, and a reference missing an era does not, each with its reason. A mutation table: each test goes red with its branch of the rule removed.
- [ ] Commit the rule and its test alone. That commit is the registering commit, made before any script reads a HYDAT or provincial value for either pair. From then on, take `origin/main` by merge only, never a rebase, since the script and the table name that commit (plan review, finding 13).

## Phase 3: apply the rule (#227)

- [ ] `scripts/station_hydat_join.R`. It refuses unless the rule file is its registering commit's and the tree is committed. It reads HYDAT at `wb_shipped_release` through `wet:::wet_hydat()`. It reads the provincial registry and days of snapshot 20261028 from wet's cache through `wet_station_daily(sources = "bcenv")`, and makes no download. Run it on the machine whose wet cache holds that snapshot.
- [ ] It asserts that the candidates are the pairs #227 measured (under Open decision 1a: 08JC0002 → 08JC017, 08NH0001 → 08NJ168; `data/checks/departure_donors_20260717_20261028.txt`, section 4).
- [ ] It writes `inst/extdata/station_sources/hydat_join_20261028.csv`, one row per candidate pair, with these columns: provincial number, HYDAT number, reference gauge and distance, counted years in each era, the provincial median, the HYDAT range, verdict and reason. Its provenance columns are the provincial snapshot, the registry's md5, the provincial days key (`wet_bcenv_days_key()`), the regulation file's md5, each HYDAT gauge's last HYDAT day, the HYDAT release and the rule's registering commit.
- [ ] It writes the report `data/checks/station_hydat_join_20261028.txt` (each pair's reference, years, ratios and verdict), byte-identical on a rerun. Run logs go under `data/logs/242/`.
- [ ] If neither pair joins, stop after the report and put it to the owner: ship the reader with no joins, or stop the batch at the report.

## Phase 4: the reader (#227)

- [ ] An internal `wet_hydat_joins(snapshot)` reads the join table, with no table meaning no joins. For an asked number in the table, it refuses (class `wet_registry_conflict`) a table built from another provincial registry md5, other provincial days or another regulation file. It refuses a HYDAT number joined by two stations and a provincial station joining two. It returns the pairs that joined.
- [ ] `wet_station_daily()`: where `"hydat"` and `"bcenv"` are both in `sources` and an asked HYDAT number has a joined pair, the provincial station's days after the last day the federal sources gave it come back under the HYDAT number, with `source = "bcenv"` and the provincial `status`. The provincial number still reads under its own number. Only a station with at least one federal row in this call is joined. Rewrite the roxygen sentences that say the two records are never joined, and `@param sources` ("the first three read HYDAT-numbered stations only") and `@param snapshot` ("read only for stations that are not HYDAT-numbered").
- [ ] `wet_station_list()`: add the `continues_hydat` column (the joined HYDAT number, else `NA`). It goes on the provincial rows, the Tool's and Hakai's `data.frame()` calls (`NA_character_`, or the `rbind()` fails) and `wet_station_list_empty()`. The table is read after `wet_bcenv_stations()`, so an unpinned snapshot still fails with "no tracked manifest". Rewrite its "never joined" paragraph, the `@return` and the example. Update the exact column set in `tests/testthat/test-wet_station_list.R` and keep its `read_with()` test (a directory with no join table) passing.
- [ ] Offline tests with a stubbed registry, join table and provincial reader:
  - the provincial days come only after the federal end, under the HYDAT number, with their source and status;
  - there is no join without `"bcenv"` or without `"hydat"`;
  - there is no join with HYDAT mocked to fail, or with a HYDAT fixture that lacks the station;
  - the joined days are identical with and without `"provisional"` in `sources`;
  - a pair that did not join is not joined;
  - a table with another registry md5, other provincial days or another regulation md5 is refused for a joined number and ignored for an unjoined one, as are a HYDAT number joined twice and a provincial station joining two;
  - no table means no joins, with no warning;
  - a call with HYDAT numbers alone and no joined number opens neither registry nor reader (the test at line 311 still passes);
  - `from`/`to` trim the joined days, and the seam gap is warned about;
  - the shipped table's HYDAT numbers equal the registry's `hydat_site` for its stations, and `wet_bcenv_snapshot` has a valid table.
- [ ] A live test: 08NJ168 under `sources = c("hydat", "bcenv")` with `local_hydat_pinned("20260717")`, skipped where the snapshot's cache is absent (as the Deep Creek test is). It asserts the provincial years come back under 08NJ168, that every one of their statuses is `"provisional"` or `"unchecked"`, and the seam warning's text.
- [ ] Callers: re-check that no tracked report moves (every script reading 08JC017 or 08NJ168 passes `sources = "hydat"`; the default-sources callers read 08EE013 and 08EE003 only), and record it.

## Phase 5: the research file, the docs and the record

- [ ] `research/station_sources.md`: add a section on a HYDAT gauge continued by the provincial station at its site (the rule, its registering commit, the measured verdicts and the reports the join would move). Revise the sentences elsewhere in the file that say the two records are never joined, and update the header date.
- [ ] `CLAUDE.md`: the provincial files' data-source bullet and the scripts list name the join script, its rule, the shipped table and the report, and say that a provincial registry rewrite means rerunning `scripts/station_hydat_join.R`. `data-raw/station_sources_snapshot.R`'s header says the same.
- [ ] If Open decision 3 is answered (a), file the follow-up issue naming move 26, kept out of `planning/backlog.md`.
- [ ] `NEWS.md`: add a `# wet (development version)` heading (the file opens at 0.11.3) and a bullet under it, and `Bump: minor` in the PR body, since this changes what a caller reads.
- [ ] `devtools::document()`, a per-file lintr compare against `origin/main`, `devtools::test()` and `pkgdown::check_pkgdown()` (no export is added).

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- #277: the offline test fails on a stand-in chain that repeats or skips a day, and passes on a whole one. The live test passes, or skips with its stated reason, on the day it is run.
- #227: the rule file's test holds every verdict branch, each shown red with that branch removed. The join script refuses an edited rule and reproduces its report byte for byte on a rerun. The reader's offline tests cover the cut, the labels, the refusals and the absent-source cases. The live 08NJ168 test reads the joined years where the cache is present.
