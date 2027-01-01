# Task: Backlog move 57: The published files at their new address, and where a new HYDAT release comes from (#417)

**If we do it:** reading the published trees costs their publisher nothing up to 1 TB a month, and a new HYDAT release is fetched in a way we have decided on. **If we never do:** each full download of the flow tree is billed, and each new release fails partway or is taken from a folder scripts are asked to leave alone.

Two batches, one pull request: batch 71 (#409) is Phase 1, batch 72 (#405) is Phase 2.

## Decided at the gate

No pane gate: parked for the coordinator's plan gate (2027-01-01). Mechanism, settled while planning:

1. **The default moves, and the owner's question in batch 71 is not reached.** It was to be asked only if the new address keeps an uploaded part. It keeps no copy between requests: the delivery network's only behaviour uses the managed policy "CachingDisabled" (minimum, default and maximum time to live all 0), its one origin is the bucket, and repeated reads of one part were each passed to the bucket (2027-01-01, `findings.md`). So the default does not wait for move 53's upload either, and no publish script gains a cache header.
2. **The publish scripts keep the bucket's own address**, for what is live and for the check after an upload. That check then does not depend on a setting held outside this repo.
3. **One internal comparison, `wet_catalog_same()`**, says whether two manifest addresses are one source. Everything that now asks `identical(<address>, <default>)` asks it. No vignette bundle and no tracked report is rewritten.
4. **The article prints wet's default address**, not the one stored in its bundle, since that sentence tells a reader where to start.
5. **`R/wet_hydat.R` joins the publish list** (`scripts/discharge_publish_own.R`), with its reason in both `own_reached` and `fit_reached`, rather than the tables being made again. The function hands a script the path of a file whose own `VERSION` is the release the script named; how a missing file gets there changes no value read from it. The entry holds only while the function returns a path and refuses a file of another release, and its comment says so.
6. **Nothing is published and no table is rebuilt.** The air, catchment and scenario trees need their own BUILD before their next upload, as the issue says; none is waiting.
7. **`README.md` keeps naming `tidyhydat::download_hydat()`** for a reader's own HYDAT: that is a person running another package's function, and wet's station functions read the directory it fills.
8. **No comment in a file the flow tables are built from is touched.** The publish guards compare whole files, so an edited comment in `scripts/wb_fit_lib.R` or `scripts/pcic_routed_lib.R` would ask for the tables again. Both stay as they are: the first stays true, and the second calls the source "the fresh-bc bucket", which the new address still serves.

## Open decisions

1. **When a new HYDAT release comes out, does a person download it in a browser, or does wet fetch it with one request?** HYDAT is the federal flow record. Its publisher's `robots.txt` asks scripts not to read the folder it is in. This comes up only at the first fetch of a new release, a few times a year; every release already in use has a backup.
   - (a) Recommended: a person downloads it. wet says which file to get, from where and where to put it, then checks it as it does now; the full check of a new file, about half a minute, is one line wet tells them to run. It costs a few minutes at each new release, as was done for the October 2026 one. On a computer without the file, the tests that need it are skipped rather than downloading about 1 GB. Nothing is deleted or published, and it can be changed back later.
   - (b) wet sends one request for the file, only when a person asks for a release. It saves those minutes, and a script then reads a folder the publisher asks scripts not to read. It can be changed later, but a request already sent cannot be taken back.
   If not answered: batch 72 is not built. The published files' new address goes out alone, wet goes on downloading HYDAT as it does today, and #405 stays open for the next sweep to place.

## Phase 1: The published files read at their new address (batch 71, #409)

- [ ] Before building: the backlog's members re-check for batch 71, as `/planning-init` step 4 gives it
- [ ] Read the owner's answers first: the issue body's last `### Answered at the plan gate` subsection; record them under "Decided at the gate" and move them out of "Open decisions" (the last one out takes the heading with it)
- [ ] `git fetch`; merge `origin/main` if it moved. If move 53 has merged, keep its wording where both touch a file
- [ ] Read the new address again, before the default moves, by the commands in `findings.md`: the cache policy and its three times to live, and three reads in a row of one part of each tree, each passed to the bucket. Record them with the time there. Without access to the policy, read the headers alone and say so. If a part is kept, leave the default where it is, write the issue's gate question under "Open decisions", and go on with the rest
- [ ] Tests first, `tests/testthat/test-wet_catalog.R`: `wet_catalog_same()` is TRUE for one tree at either address, both ways round and for each of the four trees; FALSE for another tree, a local path, another bucket, a host that only begins with the bucket's, `NULL` and `NA`
- [ ] `wet_catalog_same()` in `R/wet_catalog.R`, internal: each address with the bucket's `https://fresh-bc.s3.us-west-2.amazonaws.com/` prefix replaced by the new one, then `identical()`. The addresses are literals in each file, since `R/wet_air_daily.R` loads before `R/wet_catalog.R`
- [ ] `scripts/discharge_publish_lib.R` and `scripts/air_publish_lib.R`: the `stopifnot()` asks `wet_catalog_same()`, and a comment says why the script keeps the bucket's address. `scripts/scenario_publish_lib.R` and `scripts/segment_traits_lib.R` need no edit; their two tests (`test-scenario_publish_lib.R`, `test-wet_segment_traits.R`) ask the same function, and every one of the four publish addresses is held to begin with the bucket's own
- [ ] `scripts/segment_group.R` (the option, and the manifest read at the end), `scripts/segment_lut_area.R`, `scripts/wb_run_published.R` and `scripts/vignette_data_lib.R` ask `wet_catalog_same()`
- [ ] `tests/testthat/test-publish_report_live.R`: the expected line takes the publish library's address; `vd_published()` is tried with the live manifest read at each address, and refuses a local path
- [ ] `tests/testthat/test-vignette_data.R` (two lines) and `vignettes/segment-discharge.Rmd` (two checks) ask `wet_catalog_same()`; the article's "The product" line prints `wet:::wet_catalog_url`
- [ ] A test over `scripts/`, `data-raw/`, `vignettes/` and `tests/`: none of `identical()`, `expect_identical()`, `expect_equal()`, `setequal()`, `==`, `!=` or `%in%` has one of the four defaults as a direct argument. It looks at direct arguments only, so `identical(wet_catalog_same(...), catalog_live)` passes; the chunks of an `.Rmd` are taken out before parsing; the exceptions are the three lines of `test-wet_catalog.R` that test the default itself (`:363`, `:364`, `:393` at 8f31e28b), named in the test. It skips where `scripts/` is not shipped, as `scripts_dir()` in `test-publish_own.R` does, and asserts that it read the four scripts above and the article. Shown to fail on a planted line in each of the two kinds of file
- [ ] `devtools::test()` passes with the defaults still on the bucket; commit
- [ ] The five defaults move: `wet_catalog_url` (`R/wet_catalog.R`), `wet_scenario_catalog_url` (`R/wet_segment_monthly.R`), `wet_air_catalog_url` (`R/wet_air_daily.R`), `wet_traits_catalog_url` (`R/wet_segment_traits.R`), and the default of option `wet.pcic_years_url` (`R/wet_pcic_years.R`, whose two comments on the bucket are brought up to date); key paths unchanged. Test first: `test-wet_catalog.R` holds the four constants to their new addresses written out, since every other check takes either address. `tests/testthat/test-wet_pcic_years.R` takes the new address and gains the option set to the bucket's. `?wet_catalog` names the new address and says each option still takes the bucket's; `devtools::document()`
- [ ] Live check, options unset, from the branch: the four catalogs and `wet_catalog_verify()` over every file they list; `wet_segment_monthly()`, `wet_segment_daily()`, `wet_segment_traits()` and `wet_air_daily()` for one group each, equal to the same read with the options on the bucket; one PCIC year's size by a HEAD. The article's shown recipe run as written. Times and counts in `findings.md`
- [ ] The article rendered before and after against the branch installed in a scratch library: the text and the `href`s differ only in the manifest's address
- [ ] Tests, lintr per changed file against `origin/main`; commit

## Phase 2: Where a new HYDAT release comes from (batch 72, #405)

Written for (a). Under (b), the tests box and the `R/wet_hydat.R` box are replaced by the one marked "(b) only". With no answer, none of this phase is built: say so in the pull request, and leave #405 open.

- [ ] Before building: the backlog's members re-check for batch 72, as `/planning-init` step 4 gives it
- [ ] The answer to open decision 1, read from the issue body; with none, go to Phase 3
- [ ] Tests first, `tests/testthat/test-wet_hydat.R`: a missing release stops with class `wet_hydat_unavailable`, and its message names `Hydat_sqlite3_<release>.zip`, the page to get it from, that it is unzipped and its `.sqlite3` file put at the cache path with that folder made first, the line that runs the full check, and the backup; nothing is created in the cache; `wet_hydat(release, integrity = TRUE)` runs SQLite's `quick_check` and refuses a file that fails it, which the default call is shown not to; the cached, wrong-release, truncated and malformed-argument tests stay as they are. The tests of the download, of a partial directory and of ECCC's current release go with the code they test
- [ ] `R/wet_hydat.R`: a missing release stops with that message, which also says ECCC keeps only its newest release, so an older one comes from the backup or another copy. `wet_hydat_remote()`, `wet_hydat_download()` and `wet_hydat_fetch()` go. The page count against the file's size and the `VERSION` are checked on every call, as now. The full check a download gets today (`integrity = TRUE`, 33 s on a 1.3 GB file) stays, as an argument of `wet_hydat()` the message tells a person to use once on a new file. The header comment says why wet does not download. The page named is `https://collaboration.cmc.ec.gc.ca/cmc/hydrometrics/www/`, which tidyhydat's own message names; a person opens it, no script does
- [ ] (b) only, in place of the two boxes above: `wet_hydat()` takes an argument a person sets to ask for the file, off by default, so no test or script sends a request by itself; it sends one GET for `Hydat_sqlite3_<release>.zip` with the user agent `wet`, no index read and no retry, then unzips it and names its one `.sqlite3` file `Hydat.sqlite3`, which tidyhydat did; an HTTP error status stops with `wet_hydat_unavailable` and the message above; the partial directory, the integrity check and their tests stay
- [ ] `tests/testthat/helper-hydat.R`: its comment no longer says a release still served is downloaded
- [ ] `scripts/discharge_publish_own.R` gains `R/wet_hydat.R` with its reason, beside `R/wet_station_daily.R` rather than at the end, where move 53 adds its own; `own_reached` in `tests/testthat/test-publish_own.R` gains it because `scripts/wb_output.R` opens HYDAT through it, for the river mouths in its report, and `fit_reached` because `scripts/wb_stations.R` and `scripts/wb_shape_daily.R` do and read the release named whichever way the file arrived. The test that no listed file is one the tables are built from passes, and fails with either entry taken out
- [ ] `git grep` for what still says wet downloads HYDAT, in code, comments, `CLAUDE.md` and `research/`; each is corrected or is a dated record. Edit no file under `R/` or `scripts/` that is not in `publish_own` (decision 8)
- [ ] Tests, lintr per changed file, commit

## Phase 3: The documents and the pull request

- [ ] `research/discharge_publish.md`: "What is published now" gives the new address beside the bucket's; "Where" says the new one keeps no copy, by which setting and when it was read, that the publish scripts stay on the bucket, and that if copies are ever kept, parts need a cache header or a clearing after each upload before readers stay on it. `research/pcic_scenarios.md` gives the scenario manifest's new address. `research/README.md` only where a row moved
- [ ] `CLAUDE.md`: the published trees' address and the bucket's role, `wet_catalog_same()`, and the two HYDAT lines under "Data Sources"
- [ ] `NEWS.md`, one bullet under the development heading: the new default, that the old address still works and how to set it, that a table loaded after this names the new address in its comment, and where a missing HYDAT release comes from (if Phase 2 was built). No version change; the pull request body carries `Bump: minor`
- [ ] The bodies of #409 and #405 edited to what was measured and built
- [ ] `devtools::document()`, `devtools::test()`, `pkgdown::check_pkgdown()`, `devtools::check()`
- [ ] `/code-check branch`, three rounds at least, ending on planted defects: each comparison put back to `identical()`, one default left on the bucket, one publish address moved off it, the message without its page, each shown to fail a test
- [ ] `/planning-archive`, then `/gh-pr-push`; the pull request closes #417 and #409, and #405 if Phase 2 was built, and says that a branch with a finished BUILD (move 53) uploads before it merges this

## Owed at the end (reported, done after merge)

- [ ] The air, catchment and scenario trees are each built again before their next upload, since files in their code lists changed
- [ ] After move 53's upload, one part it overwrote is read at both addresses and the two ETags are equal: the policy says so, and this is the first overwrite that can show it

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the comparison by its table of addresses and by the planted defects; the moved defaults by the same files and the same values read at both addresses; the article by its text before and after; the HYDAT stop by its message and by a cache left empty; the publish list by its own test failing without each entry.
