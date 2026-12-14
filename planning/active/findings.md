# Findings — Backlog move 26: A newer provincial pin, Hakai's other watersheds, and a HYDAT gauge continued at its site (#242)

## Issue context

**If we do it:** the provincial record is read from a current copy, Hakai's other four watersheds are stations of their own, and a HYDAT gauge whose record stopped, at a site a provincial station now measures, carries its record into recent years, so a departure there is read from the gauge's own baseline. **If we never do:** the province's revised 2021 months and the months since the pinned copy stay unread, four central-coast records stay unread, and the two records at a shared site stay separate.

Order: `planning/backlog.md`, move 26. Run `/planning-init <this issue>`: one PR for batch 30. Batch 29's #233 shipped in PR #250; #232 waits on the province republishing its 2019–2021 archive and is now a single in `planning/backlog.md`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 26, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 29: a newer provincial pin, and Hakai's other four watersheds (done for #233 in PR #250)

**Why here:** both rebuild the station registries and rerun the regulation status once (#232, #233), and the newer pin adds the recent years batch 30's join carries. Both were split from move 17.

**Touches:** `data-raw/station_sources_snapshot.R`, `inst/extdata/station_sources/`, `scripts/station_regulation.R`, `scripts/station_sources_hakai.R`, `scripts/station_sources_harvest.R`, the bound, harvest and regulation reports under `data/checks/`, `research/station_sources.md`.

**Decided at the gate:** the snapshot date; the check on the picked stations that the new copy's January to September 2021 is the portal's, before it is trusted; whether the regulation rule's version moves when a third registry is hashed.

| issue | title |
|---|---|
| #233 | Hakai's other four Calvert and Hecate watersheds as stations of their own |

## Batch 30: a HYDAT gauge continued by the provincial station at its site, and the live chaining test

**Why here:** it extends the chaining rule moves 13 and 17 settle, at the two sites where a natural HYDAT gauge with a 1981–2010 baseline gains years (#227). The live test of the HYDAT, provisional and real-time chain (Buck Creek, 08EE013), in the same test file, also stops failing on a day ECCC's real-time feed holds nothing past the provisional archive, with an offline test on stand-in sources that still fails when a source repeats or skips days (#277).

**Touches:** `R/wet_station_daily.R`, `R/wet_station_list.R`, `inst/extdata/station_sources/`, `tests/testthat/test-wet_station_daily.R`, `research/station_sources.md`.

**Decided at the gate (the owner's: it changes what a caller reads):** whether `wet_station_daily()` returns the provincial days under the HYDAT number or a helper joins them; the same-flow check before any join; how provisional days are labelled beside HYDAT's.

| issue | title |
|---|---|
| #227 | Continue a HYDAT gauge's record with the provincial station at its site |
| #277 | Live Buck Creek test fails when real-time adds nothing past the provisional archive |


## Decisions

The owner's, 2026-11-26, at a plan gate for this move:

1. **How a caller reads the joined record (#227).** `wet_station_daily()` returns the provincial days after the HYDAT gauge's last federal day under the HYDAT number. Those days keep `source = "bcenv"` and the provincial `status` (`"provisional"` or `"unchecked"`, never `"approved"`). The provincial station is still listed and read under its own number, and `wet_station_list()` gains a column naming the HYDAT gauge each station continues.
2. **The same-flow check (#227).** A rule registered before any value is read. Each record's monthly flow is taken as a ratio to the nearest natural HYDAT gauge whose record spans both eras. A pair joins only where the provincial years' median ratio lies inside the range of the HYDAT years' yearly medians. A pair that fails stays unjoined, with the reason reported. (Neither pair overlaps in time, so no direct comparison exists.)
3. **The regulation rule (#233).** A dated Amendment 4 to `scripts/station_regulation_rule.R` grows the population to Hakai's stations of their own, with nothing else changed; the registering commit moves with it.
4. **Trusting the new pin (#232).** A rule registered before the new copy is read. At each station the #190 portal comparison picked that both copies hold, the new pin's January–September 2021 must equal the portal's on at least 99.9 % of compared hours. Off-the-hour spans are compared against the portal's points within each hour, at the same bar. A station that fails stops the pin and goes back to the owner.

Answered at the plan gate, 2026-11-26, and confirmed at the resume, 2026-11-27: every open decision as recommended, and build. The snapshot is named by its UTC download date (YYYYMMDD); the new pin becomes the default, with the 20261028 manifest and provincial registry kept; Hakai's own stations keep WTS693, WTS708, WTS819 and WTS1015; a fresh portal export of the four off-hour stations on the pin's day; batch 30 builds in its own PR after this one.



**No new provincial pin in this move's first PR** (the owner, 2026-11-27). The province's archive holding January–September 2021 is byte-identical to the 20261028 pin's, so a newer pin fails the bar registered under decision 4 at four stations (#232's body has the measurement). The PR ships #233 against the 20261028 pin; #232 waits for the province; batch 30 (#227) follows in its own PR.


## Member issues at planning (2026-12-13)

### #227

**If we do it:** a HYDAT gauge whose record stopped, but whose site a provincial station now measures, carries its record on into recent years, so a departure there can be read from the gauge's own baseline instead of from donors. **If we never do:** the two records stay separate: `wet_station_list()` names the HYDAT station at each provincial station's site (`hydat_site`) and leaves the join to the caller.

Filed from backlog move 18 (#211, #202), which tested the natural stations outside HYDAT as departure donors and found none has a 1981–2010 baseline of its own. Not in `planning/backlog.md`: the next `/backlog-sweep` places it.

## What was measured (2026-11-25, HYDAT 20260717, station snapshot 20261028)

16 natural stations outside HYDAT sit at a HYDAT site. At 2 of them a natural HYDAT gauge with a 1981–2010 baseline gains years it lacks:

- 08JC017 (HYDAT 1997–2007) and 08JC0002 (2016–2020);
- 08NJ168 (HYDAT 1983–2015) and 08NH0001 (2016–2026).

## To establish

- Whether `wet_station_daily()` should return the provincial days under the HYDAT number (as a Water Tool gauge at a provincial site already continues the provincial record before it begins), or a separate helper joins them; either changes what a caller reads for those sites, and `wet_station_list()` documents today that the two are never joined.
- Whether the two records measure the same flow: an overlap, a rating change, or a moved gauge would each show as a step.
- How the joined record's provisional and unchecked days are labelled beside HYDAT's approved ones.


### #277

**If we do it:** the live station-flow test says what it checks again: that a real-time source continues a record where one exists, without failing on days when ECCC's feed has nothing past the provisional archive. **If we never do:** the live suite fails whenever the provisional archive catches up with the real-time window, and a real chaining fault would read like that noise.

## Problem

`tests/testthat/test-wet_station_daily.R:291`, "live: Buck Creek runs from HYDAT through provisional to real-time", failed on 2026-12-04: ECCC's real-time feed (`tidyhydat::realtime_ws()`) returned no day after the last day water-temp-bc's provisional archive holds for 08EE013 (Buck Creek; an earlier copy of this body named 08EE004). The test assumes real-time always reaches past that archive: `expect_setequal()` at line 291 asks for all three sources, and `expect_gt(max(d$date), Sys.Date() - 10)` at line 293 asks for a day in the last ten, which only real-time can give. The real-time feed covers about 18 months and the archive is filled monthly, so the two can end on the same day.

## Proposed approach

- Assert the chaining property (each source starts after the one before it ends, and no day is repeated) and skip the real-time expectation, saying why, when the feed holds nothing past the archive, the `max(d$date)` expectation with it.

## Done when

- The live test passes on a day when real-time adds nothing, and says so in its skip.
- An offline test on stand-in sources fails when a source repeats or skips days, so the chaining check is held without the network.

Found during move 20 (#236), which does not touch station flow.


## Exploration notes (2026-12-13, tree at cefa3c0b)

- `R/wet_station_daily.R`: the federal chain (`hydat`, `provisional`, `realtime`) reads whole records and cuts each later source with `wet_daily_after()`. Non-HYDAT numbers go to `bcenv`, `bcwatertool` and `hakai`. A station-day given twice is refused. A registry continuation (`wet_continue_days()`) renames a Tool or Hakai row to the provincial number it continues, cut by the registry's `continues_before`, not by the rows read.
- `R/wet_station_list.R`: `hydat_site` (same stream name within 1 km) and `hydat_km` come from `bcenv_20261028_hydat.csv`. The docs say the two records are never joined.
- The two pairs in the registry: 08JC0002 (Corkscrew Creek, 2016-09-01 to 2020-06-03, `hydat_site` 08JC017 at 0.03 km) and 08NH0001 (Five Mile Creek, 2016-07-29 to 2026-10-19, 08NJ168 at 0.06 km). `regulation_20261028.csv` reads both natural (08NH0001 with licensed use at 8.5 % of flow). The registry's own `regulation` column reads "unknown" for both: it is the survey's, not the shipped status.
- `regulation_20261028.csv` records the md5 of each registry it was built from, so any edit to `bcenv_20261028_hydat.csv` stales it: hence a separate join table.
- `data/checks/departure_donors_20260717_20261028.txt`, section 4, lists the 16 natural stations outside HYDAT at a HYDAT site with their HYDAT flag. 08JC0002 at 08JC017 has flag 0 and 3 migration window-years, and 08NH0001 at 08NJ168 has flag 0 and 8.
- `tests/testthat/test-wet_station_daily.R`: the live Buck Creek test is at line 281 (`expect_setequal()` of three sources, then `expect_gt(max(d$date), Sys.Date() - 10)`). The offline chain tests at lines 132–259 already cover cuts and seam gaps, with no reusable chaining check.
- `wet_station_daily()` callers in `scripts/` and `data-raw/`: `departure_donors.R` (and its rule), `departure_pcic.R`, `departure_site.R`, `station_departure.R`, `station_sources_hakai.R`, `station_sources_harvest.R`, `station_sources_portal.R`, `wb_shape_daily.R`, `data-raw/station_sources_{bcwatertool,hakai,snapshot}.R` and `data-raw/station_vignette_data.R`.
