# Independent read of Amendment 1 (Plan agent, 2026-12-06)

A Plan agent read `scripts/runoff_products_rule.R` as an outside checker before the registration commit, asked for open choices, prose/code disagreements, conflicts with lines 1–186 and vague "as seen" statements. It returned 30 items in its reply (a Plan agent cannot write); the session wrote this file. Each item was folded into the amendment before registration, so none needed an Amendment 2.

| # | Item | Verdict |
|---|------|---------|
| 1.1 | product not pinned | folded: the run stops unless Q is [85, 6,838,900] and time is 1940–2024 |
| 1.2 | year of a value | folded: calendar year of the stamp, the start of the year it averages |
| 1.3 | "all 30 required" had no consequence | folded: `rp_geo_mean()` stops the run |
| 1.4 | DSContArea source and units | folded: the model table, m², /1e6 against A_FWA |
| 1.5 | which HYDAT location | folded: STATIONS of HYDAT `rp_release`, NAD83 |
| 1.6 | which reaches are candidates; LINKNO not in store | folded: `streams_<n>.gpkg` lines; a missing LINKNO stops the run |
| 1.7 | two gauges on one reach | folded: each gauge scored |
| 1.8 | "nearest in area" two readings | folded: by the pick's order; distance reported too |
| 1.9 | the gauge's own years undefined | folded: the complete years behind `cal$obs`; per gauge and zone median |
| 1.10 | plumbing reaches and formula | folded: `rp_geo_plumbing_pick()` and the formula |
| 1.11 | fit not named | folded: the shipped fit the report runs on, named by run and scoring md5 |
| 1.12 | which of the original reported items apply | folded: only the first; no NSE |
| 2.1 | character ids sort lexically | folded: `is.numeric(river_id)` |
| 2.2 | "all 30" not in code | folded: `rp_geo_mean()` |
| 2.3 | plumbing only in prose | folded: function and formula comment; `rp_geo_plumbing_n` replaced by positions |
| 2.4 | area units | folded |
| 2.5 | distance reported for no eligible reach | folded |
| 3.1 | coverage and period lines not said to be replaced | folded: lines 35–37 replaced, 59–73 not applied, 39–58 and 75–79 apply |
| 3.2 | "versions" clause | folded: GEOGLOWS has no first-version verdict; the other two the same on one fit |
| 3.3 | references only | folded |
| 3.4 | "does not enter the error" overstated | folded: enters through the depth of the differing area |
| 3.5 | machinery limits | settled by 1.3 |
| 4.1 | the first version's report not listed as seen | folded, with move 28's acceptance report |
| 4.2 | prior-art row not listed | folded |
| 4.3 | time values decoded or not | folded: metadata only, no coordinate values decoded |
| 4.4 | unit-102 columns | folded |
| 4.5 | listing only | folded |
| 4.6 | "no skill reported" | folded: no number on any page read; papers not read |
| 4.7 | uncorrected is inferred | folded |
| 4.8 | "every BC river" | folded: "covering BC" |
| 4.9 | dates per group | folded |
