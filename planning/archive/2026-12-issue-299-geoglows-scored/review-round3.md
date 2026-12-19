# Code-check round 3 (#299)

## Checklist read

- `index`: opened; its Python section and about the first third of its R section read, the rest used through the same headings in the repo's `CLAUDE.md`.
- `code-check-python.md`: in full (no Python in the diff).
- `code-check-r.md`: 11 of 136 headings read (125 not), the longer ones to their first 2,600 bytes: `system2(stdout = TRUE)`; `download.file(quiet = TRUE)`; `source()`ing a config; `$` on a list partial-matches; Rscript reads a script as it runs; `tolerance` in testthat; A `skip_if_not()` skips; testthat counts an uncaught error; A `pkg::` call in a test; `identical()` on two reader results; `on.exit()` at a script's top level.
- `code-check-spatial.md`: 8 of 101 read (93 not), same cut: terra `extract()`; sf and terra can link different GDALs; gdalcubes `chunk_status`; terra reads a multi-variable NetCDF; GDAL caches a failed open; FWA lookup area; A name is not a key; A GDAL failure partway through `st_read()`.
- `code-check-shell.md`: 2 of 77 read (75 not): A verification command can be shadowed; `aws s3 cp` cannot tell.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, table rows skipped; and 4 of the other 25: Documentation Staleness; An assertion that matches an interpolated value; Do not edit files a long test run is reading; Secrets in Committed Files (21 not).

index, diff and changed files read from file

## Findings

- **[severity: fragile]** research/runoff_products.md:37 — INSIDE a round 2 fix. "The dry north-east is the exception" names one exception where section 10 of the report shows two. The Nechako Plateau (zone 08) is dry interior too, and does not run high: its 7 matched gauges have a median of −13.4 %, its 6 in the driest quarter a median of −3.9 %, and two of those (08KC001 at −50.1 %, 08KC003 at −45.0 %) are the two lowest values in the whole quarter, lower than any gauge in the Northern Interior Plains. Of the 14 driest-quarter gauges that run low, 5 are in the Northern Interior Plains, 3 in the Nechako Plateau and 3 in the Northern Rocky Mountains. The quarter's +37 % comes from the southern plateaus: the Fraser Plateau (17 gauges, +62 %), the Southern Thompson Plateau (7, +76 %) and the Okanagan Highland (3, +34 %). The file's own log (line 75) lists the Nechako Plateau at −13.4 %. The short form "high in the dry interior" (runoff_products.md:11 and :37, runoff_prior_art.md:60, research/README.md:27, NEWS.md:3) has the same limit. Say "the dry southern interior", or name the Nechako Plateau beside the Northern Interior Plains.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/runoff_prior_art.md:123 — INSIDE a round 2 fix (the "Licences to confirm" line). TerraClimate was added, but GRUN is still missing: line 66 of the same file says its "data licence not confirmed (figshare's API gave none on 2026-12-19)". The list now holds every other product the tables mark unverified, conflicting or resting on an older read (CGIAR's soil-water balance, ET0 v3.1, TerraClimate, GLEAM4, ClimateNA/AdaptWest, Canada1Water), so a reader takes it as complete and GRUN's licence as settled.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: bug]** research/runoff_prior_art.md:12 (section 0) — the pointer for "PCIC's gridded runoff" as scored at the calibration gauges is "(`runoff_products.md`, `pcic_hydrology.md`)". Neither holds that score: `runoff_products.md` does not mention the gridded run, and `pcic_hydrology.md` gives only routed PCIC's year-to-year departure skill. The score (25.3 % at 178 gauges) is in `water_balance_method.md` §0, which the same product's row (line 59) names correctly. Add that file to line 12. This is round 2's pointer defect in a second place, not inside its fix.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** research/runoff_prior_art.md:58 (rank 1, Access / licence) — the row round 2 fixed, in a cell that fix did not touch. "PCIC OPeNDAP" is wrong for the channel-scale product. `pcic_hydrology.md:28` says the gridded OPeNDAP portal "holds no CMIP6 run", and lines 36-41 give this product's access as the `/chyp` portal, with CSV per feature and NetCDF for networks; `wet` reads it from PCIC's `/hydromosaic` API. The cell predates the branch, but the file's header dates its re-read to 2026-12-19 and this row was revised twice in it. OPeNDAP is right for rank 2.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** CLAUDE.md:49 — INSIDE a round 2 fix. "no discharge is decoded before the checks on the crosswalk table, the gauges and both stores pass" is still wider than the code. One check on both stores, the yearly store's 1981-2010 means against the daily store's (scripts/runoff_products_compare.R:681-690), decodes Q from both to run, so it comes after. The script's header (lines 26-29) has the right limit, "both stores' metadata, time and river_id"; the two copies of the sentence were fixed in different words. Use the header's words here.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## The mechanism

A fact is stated in several places, each written by hand from memory of the others, and a fix edits the sentence a reviewer quoted rather than every copy of the fact. All five findings are that shape: a summary sentence without the exceptions its table holds, a closing list kept apart from the cells it gathers, a pointer in section 0 that differs from the one in the row, one cell of a row left behind when its neighbours were revised, and one sentence in two files fixed two ways.

### Facts stated in more than one place

| Fact | Where | Verdict |
|---|---|---|
| GEOGLOWS a median 20 % low at 217 matched gauges | runoff_products 11; prior_art 60; README 27; NEWS 3 | agree; report −20.2, n 217 |
| GEOGLOWS's pattern by region | runoff_products 11, 37; prior_art 60; README 27; NEWS 3 | same words; all too wide for the Nechako Plateau (finding 1) |
| TerraClimate a median 33 % low, mostly precipitation | runoff_products 7, 55; prior_art 62; README 27 | agree |
| TerraClimate "theirs" | runoff_products 7 (13 zones, one more unstable); README 27 ("most zones") | agree only over the 25 zones with a verdict (13); it is 13 of all 29. The count was 14 on the fit before blending |
| TerraClimate's share NSE, 0.55 against 0.94 | runoff_products 13; prior_art 62 | agree |
| TerraClimate's licence | prior_art 44, 62, 123 | agree since round 2 |
| Other licences to confirm | prior_art 42, 43, 46, 47, 66, 69 against 123 | GRUN (66) missing from 123 (finding 2); the rest agree |
| TerraClimate has no glacier or groundwater term | runoff_products 20; prior_art 62 | agree; prior_art limits it to what the paper describes |
| Isolines a median +2 %, drawn from the gauges | runoff_products 9, 29; prior_art 63; README 27 | agree |
| Routed PCIC a median 3 % low at 283 gauges | runoff_products 7; prior_art 58 | agree; the pointer is right since round 2 |
| Routed PCIC the default published flow | prior_art 12 ("most segments"), 58 ("where it reaches") | 12 agrees with the report (71.0 %); 58 is loose, since the balance is picked where routed is far low |
| Where the channel-scale product covers | prior_art 58; pcic_hydrology 47 | agree since round 2 |
| How the channel-scale product is accessed | prior_art 58; pcic_hydrology 28, 36-41 | disagree (finding 4) |
| Where PCIC's gridded score is | prior_art 12, 59 | disagree (finding 3) |
| Products not scored | prior_art 12 (six), 125 (three) | agree; 125 is a subset and does not say "only" |
| BC Water Tool's estimates not released | prior_art 12, 21, 71; pcic_scenarios 38 | agree |
| climr's reference map, 1981-2010 labelled 1961-1990 | prior_art 20, 33, 34 | agree |
| CGIAR the base of the shipped AET; `cfu` ships | prior_art 11, 42, 48; water_balance_method 11 | agree |
| MOD16 scored and not chosen | prior_art 11, 45 | agree |
| Blocked CV, leave-one-out, headwater and nested scores | prior_art 13, 19, section 4 items 1 and 2 | agree with the validation report (27.5, 25.4, 30.6, 28.4, 17.8 %; 94 folds; 238 and 77) |
| Incremental areas, GLS and record-length weights not done | prior_art 13; section 4 items 3 and 4 | agree |
| BC counts in HYSETS and Caravan not measured | prior_art 84, 85, 124 | agree |
| terra's cost per polygon, 57 to 91 ms | runoff_products 45; script 410-417; CLAUDE.md 49 | agree; the script rounds to 60-90 |
| What passes before discharge is decoded | script 26-29; CLAUDE.md 49 | disagree (finding 5) |

## What was checked, and held

- **Round 2's fixes.** The coverage cell, TerraClimate's licence cell and the routed pointer match their sources. In runoff_products.md:37 the figures are right: quarters of 54, 54, 54 and 55 gauges, medians +36.5, −10.7, −28.2 and −49.4 %; all five Northern Interior Plains gauges are in the driest quarter (139 to 333 mm), median −35.2 %. The private names round 2 flagged in `task_plan.md` are gone from the file.
- **research/runoff_products.md.** The 30 disagreement-log rows' medians were compared with section 8 by script, none differing; their verdicts and evidence were read against sections 8 and 9. Also read against the report: the medians, middle halves and shares in "The answer", the zone counts per verdict, the 23 uncovered gauges by drainage, the area ratios by region, the period ratios, and the claim about zones 19 and 22 before blending.
- **research/runoff_prior_art.md.** The measured figures checked against tracked reports hold: validation, AET comparison, MOD16 cover (91.5 %), climr against ECCC (1.035, −0.08 °C), 352 natural stations. No outside source was fetched again, so the [S] claims rest on the author's and round 2's reads.
- **Other documents.** The changed lines of water_balance_method.md, pcic_scenarios.md, README.md and NEWS.md agree with the report, except as above.
- **Script and tests.** The script was read in full; since the last reviewed commit only its header comment changed. `scripts/runoff_products_rule.R` has no diff against `origin/main` and the md5 the report prints. Both `runoff_products` test files pass (27 blocks; none failed, errored or skipped). The report was not rebuilt.
- **Private facts.** A pattern search of the diff's added lines for hosts, user paths, private repositories and tools found none.
