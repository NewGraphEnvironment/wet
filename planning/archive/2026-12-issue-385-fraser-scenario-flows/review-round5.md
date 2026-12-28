## Checklist read

- index: headings of `code-check.md`; `code-check.md`: read as loaded with the project's instructions, "Mechanisms" by heading and first sentence. Language files by heading only: HEAD changes no code but one progress message.

index, diff and changed files read from file

## Enumeration

Set sizes: 249 items in `scripts/scenario_output.R` (26 comment blocks, 223 strings); 131 in `scripts/scenario_output_lib.R` (30 and 101); 17 test names and 21 comment blocks in the test file; 11 sentences HEAD changed; 22 repeated facts; 17 claims of the draft archive README. "Recount" is a script over the report's gauge rows, the request log or the cached files' sizes. Items whose verdict is "literal" are arguments, column names, formats and paths. I did not run the test suite or the build.

### 1a. scripts/scenario_output.R

| # | line | kind | text (cut) | verdict |
|---|---|---|---|---|
| 1 | 1-27 | comment | `# The Fraser's scenario flows from PCIC's gridded CMIP5 runs (#382): mean annual and monthly flow for # 198...` | claims checked one by one: periods, polygons, two commands; 10 s pause, lock, user agent, log (scenario_basis_lib.R paced_http_disk(), gridded_fetch()); no request when unset; later run-period not built, missing base file stops (lines 77-80, 253); 2099 first; database and 720 files before the cluster starts, md5s after and before writeLines(); workers; cache; byte-identical: right |
| 2 | 30 | comment | `# wb_release(), wb_report()` | both used, from that file: right |
| 3 | 30 | string | `"scripts/wb_fit_lib.R"` | literal (argument, name, path, format or separator): used as written |
| 4 | 31 | comment | `# routed_own_line_sql` | right |
| 5 | 31 | string | `"scripts/pcic_routed_lib.R"` | literal (argument, name, path, format or separator): used as written |
| 6 | 32 | comment | `# so_*, and the reader, the area rule and parity_lines()` | right (parity_lines() comes through scenario_basis_lib.R) |
| 7 | 32 | string | `"scripts/scenario_output_lib.R"` | literal (argument, name, path, format or separator): used as written |
| 8 | 35 | string | `"git"` | literal (argument, name, path, format or separator): used as written |
| 9 | 36 | string | `"status"` | literal (argument, name, path, format or separator): used as written |
| 10 | 36 | string | `"git "` | literal (argument, name, path, format or separator): used as written |
| 11 | 36 | string | `" "` | literal (argument, name, path, format or separator): used as written |
| 12 | 36 | string | `" failed: "` | message, git failure: right |
| 13 | 36 | string | `" "` | literal (argument, name, path, format or separator): used as written |
| 14 | 40 | comment | `# the tracked reports the build is held to` | three reports, all read: right |
| 15 | 41 | string | `"scenario_basis"` | literal (argument, name, path, format or separator): used as written |
| 16 | 41 | string | `"channel_scale_pilot"` | literal (argument, name, path, format or separator): used as written |
| 17 | 41 | string | `"segment_output"` | literal (argument, name, path, format or separator): used as written |
| 18 | 41 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 19 | 43 | string | `"status"` | literal (argument, name, path, format or separator): used as written |
| 20 | 43 | string | `"--porcelain"` | literal (argument, name, path, format or separator): used as written |
| 21 | 43 | string | `"--"` | literal (argument, name, path, format or separator): used as written |
| 22 | 43 | string | `"R"` | literal (argument, name, path, format or separator): used as written |
| 23 | 43 | string | `"scripts"` | literal (argument, name, path, format or separator): used as written |
| 24 | 43 | string | `"inst/vignette-data"` | literal (argument, name, path, format or separator): used as written |
| 25 | 44 | string | `"commit these first, so the recorded commit can rebuild the report:\n"` | message, `dirty` covers R, scripts, the bundles and the three reports: right |
| 26 | 45 | string | `"\n"` | literal (argument, name, path, format or separator): used as written |
| 27 | 46 | string | `"rev-parse"` | literal (argument, name, path, format or separator): used as written |
| 28 | 46 | string | `"--short=8"` | literal (argument, name, path, format or separator): used as written |
| 29 | 46 | string | `"HEAD"` | literal (argument, name, path, format or separator): used as written |
| 30 | 47 | string | `"WET_DATA_ROOT"` | literal (argument, name, path, format or separator): used as written |
| 31 | 47 | string | `"data"` | literal (argument, name, path, format or separator): used as written |
| 32 | 49 | string | `"WET_SCENARIO_OUT_FETCH"` | literal (argument, name, path, format or separator): used as written |
| 33 | 50 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 34 | 50 | string | `"0"` | literal (argument, name, path, format or separator): used as written |
| 35 | 50 | string | `"1"` | literal (argument, name, path, format or separator): used as written |
| 36 | 50 | string | `"WET_SCENARIO_OUT_FETCH is unset, 0 or 1, not "` | right |
| 37 | 51 | string | `"WET_WORKERS"` | literal (argument, name, path, format or separator): used as written |
| 38 | 51 | string | `"4"` | literal (argument, name, path, format or separator): used as written |
| 39 | 52 | comment | `# a gridded cache miss fails, asking nothing; only the fetch below lifts this` | base points at 127.0.0.1:9; lifted at :89 only: right |
| 40 | 53 | string | `"http://127.0.0.1:9"` | literal (argument, name, path, format or separator): used as written |
| 41 | 54 | string | `"pcic"` | literal (argument, name, path, format or separator): used as written |
| 42 | 55 | string | `"scenario_output"` | literal (argument, name, path, format or separator): used as written |
| 43 | 56 | string | `"logs"` | literal (argument, name, path, format or separator): used as written |
| 44 | 56 | string | `"385"` | literal (argument, name, path, format or separator): used as written |
| 45 | 56 | string | `"scenario_output_fetch.tsv"` | literal (argument, name, path, format or separator): used as written |
| 46 | 57 | string | `"data"` | literal (argument, name, path, format or separator): used as written |
| 47 | 57 | string | `"checks"` | literal (argument, name, path, format or separator): used as written |
| 48 | 57 | string | `"scenario_output_%s.txt"` | literal (argument, name, path, format or separator): used as written |
| 49 | 58 | string | `"basis"` | literal (argument, name, path, format or separator): used as written |
| 50 | 59 | string | `"pilot"` | literal (argument, name, path, format or separator): used as written |
| 51 | 60 | string | `"segrep"` | literal (argument, name, path, format or separator): used as written |
| 52 | 61 | string | `"%H:%M:%S"` | literal (argument, name, path, format or separator): used as written |
| 53 | 61 | string | `" "` | literal (argument, name, path, format or separator): used as written |
| 54 | 64 | string | `"WET_PGHOST"` | literal (argument, name, path, format or separator): used as written |
| 55 | 64 | string | `"localhost"` | literal (argument, name, path, format or separator): used as written |
| 56 | 65 | string | `"WET_PGPORT"` | literal (argument, name, path, format or separator): used as written |
| 57 | 65 | string | `"5432"` | literal (argument, name, path, format or separator): used as written |
| 58 | 66 | string | `"WET_PGDATABASE"` | literal (argument, name, path, format or separator): used as written |
| 59 | 66 | string | `"fwapg"` | literal (argument, name, path, format or separator): used as written |
| 60 | 67 | string | `"WET_PGUSER"` | literal (argument, name, path, format or separator): used as written |
| 61 | 67 | string | `"postgres"` | literal (argument, name, path, format or separator): used as written |
| 62 | 68 | string | `"WET_PGPASSWORD"` | literal (argument, name, path, format or separator): used as written |
| 63 | 68 | string | `"postgres"` | literal (argument, name, path, format or separator): used as written |
| 64 | 71 | comment | `# ---- the files, probed before the paced transport is in place -------------------------------------` | need made at :74, transport at :88: right |
| 65 | 75 | comment | `# read with the files, so the report's two counts are of one moment` | log read at :75 straight after the probe: right |
| 66 | 78 | string | `" of the "` | literal (argument, name, path, format or separator): used as written |
| 67 | 78 | string | `" files of 1981-2010 are not cached in "` | right |
| 68 | 79 | string | `" under the Fraser's box: this is not the cache rule 5 was scored from"` | right: another box or cache |
| 69 | 81 | string | `" of "` | literal (argument, name, path, format or separator): used as written |
| 70 | 81 | string | `" one-year files are cached"` | right |
| 71 | 83 | comment | `# ---- the fetch: ask, cache, exit -------------------------------------------------------------------` | right: quits at :92 |
| 72 | 84 | string | `"1"` | literal (argument, name, path, format or separator): used as written |
| 73 | 87 | string | `"to fetch: "` | literal (argument, name, path, format or separator): used as written |
| 74 | 87 | string | `" one-year files"` | right |
| 75 | 89 | comment | `# PCIC's own address, from here on` | option NULL gives the default base: right |
| 76 | 91 | string | `"fetched "` | literal (argument, name, path, format or separator): used as written |
| 77 | 91 | string | `" files; now build with WET_SCENARIO_OUT_FETCH unset"` | reached only if every file came: right |
| 78 | 92 | string | `"no"` | literal (argument, name, path, format or separator): used as written |
| 79 | 97 | comment | `# ---- the database is the one the published flow tables were built on --------------------------------` | so_hold_inputs() against the segment report: right |
| 80 | 100 | string | `"the main-flow tree, the lookup and the segments further down their river are the segment report's"` | stamped after the hold: right |
| 81 | 102 | comment | `# ---- the Fraser's polygons and segments --------------------------------------------------------------` | right |
| 82 | 103 | string | `"100"` | literal (argument, name, path, format or separator): used as written |
| 83 | 104 | string | `"100"` | literal (argument, name, path, format or separator): used as written |
| 84 | 109 | string | `"100"` | literal (argument, name, path, format or separator): used as written |
| 85 | 110 | string | `" segments with a polygon in the Fraser, the segment report counts "` | right |
| 86 | 111 | string | `" polygons, "` | right |
| 87 | 111 | string | `" segments, "` | right |
| 88 | 111 | string | `" of them further down their river"` | count of `case`: right, 11,807 |
| 89 | 113 | comment | `# four of the pilot's six Fraser sites, and rule 5's gauges with their segments from the bundle it read` | sites csv has six, all Fraser codes; four matched; segments from the bundle: right |
| 90 | 114 | string | `"scripts"` | literal (argument, name, path, format or separator): used as written |
| 91 | 114 | string | `"channel_scale_sites.csv"` | literal (argument, name, path, format or separator): used as written |
| 92 | 114 | string | `"character"` | literal (argument, name, path, format or separator): used as written |
| 93 | 115 | string | `"salmon"` | literal (argument, name, path, format or separator): used as written |
| 94 | 115 | string | `"quesnel"` | literal (argument, name, path, format or separator): used as written |
| 95 | 115 | string | `"hope"` | literal (argument, name, path, format or separator): used as written |
| 96 | 115 | string | `"lillooet"` | literal (argument, name, path, format or separator): used as written |
| 97 | 116 | string | `"inst"` | literal (argument, name, path, format or separator): used as written |
| 98 | 116 | string | `"vignette-data"` | literal (argument, name, path, format or separator): used as written |
| 99 | 116 | string | `"monthly_values.rds"` | literal (argument, name, path, format or separator): used as written |
| 100 | 123 | string | `"a site or gauge's segment is not among the Fraser's"` | right |
| 101 | 129 | comment | `# ---- the accumulations -------------------------------------------------------------------------------` | right |
| 102 | 130 | string | `"run"` | literal (argument, name, path, format or separator): used as written |
| 103 | 130 | string | `"gcm"` | literal (argument, name, path, format or separator): used as written |
| 104 | 130 | string | `"rcp"` | literal (argument, name, path, format or separator): used as written |
| 105 | 136 | string | `"run"` | literal (argument, name, path, format or separator): used as written |
| 106 | 136 | string | `"period"` | literal (argument, name, path, format or separator): used as written |
| 107 | 139 | comment | `# the headwater group scripts/mad_parity.R documents, in the Fraser` | mad_parity.R:10, default SALR: right |
| 108 | 139 | string | `"SALR"` | literal (argument, name, path, format or separator): used as written |
| 109 | 141 | comment | `# everything the database gives is read` | dbDisconnect follows the last query: right |
| 110 | 149 | string | `"secs"` | literal (argument, name, path, format or separator): used as written |
| 111 | 150 | string | `"files_md5"` | literal (argument, name, path, format or separator): used as written |
| 112 | 150 | string | `"made"` | literal (argument, name, path, format or separator): used as written |
| 113 | 150 | string | `"secs"` | literal (argument, name, path, format or separator): used as written |
| 114 | 152-154 | comment | `# PNWNAmet accumulated afresh: the same as the one kept, so the accumulations read from the cache are # wha...` | identical() on PNWNAmet; each build passes it before making any other, so the inference stands: right |
| 115 | 164 | string | `"scripts/scenario_output_lib.R"` | literal (argument, name, path, format or separator): used as written |
| 116 | 165 | comment | `# a worker makes no request either` | right |
| 117 | 165 | string | `"http://127.0.0.1:9"` | literal (argument, name, path, format or separator): used as written |
| 118 | 167 | string | `"bbox"` | literal (argument, name, path, format or separator): used as written |
| 119 | 167 | string | `"pcic_dir"` | literal (argument, name, path, format or separator): used as written |
| 120 | 167 | string | `"acc_dir"` | literal (argument, name, path, format or separator): used as written |
| 121 | 167 | string | `"basin_md5"` | literal (argument, name, path, format or separator): used as written |
| 122 | 167 | string | `"code_md5"` | literal (argument, name, path, format or separator): used as written |
| 123 | 167 | string | `"ws"` | literal (argument, name, path, format or separator): used as written |
| 124 | 167 | string | `"irr"` | literal (argument, name, path, format or separator): used as written |
| 125 | 167 | string | `"pairs"` | literal (argument, name, path, format or separator): used as written |
| 126 | 168 | comment | `# PNWNAmet alone first: its parity is the check of the path the runs then take` | clusterApplyLB on todo[1], parity before the rest: right |
| 127 | 172 | string | `"%s_%s_%s.rds"` | literal (argument, name, path, format or separator): used as written |
| 128 | 179 | comment | `# as rule 5 converted: the total-area mean, the twelve months' sum, 365 days` | 365 days is wet_mm_to_m3s()'s default, rowSums, times coverage: right |
| 129 | 182 | string | `"PNWNAmet at four of the pilot's six sites: equal; its accumulation "` | HEAD's wording, four of six: right |
| 130 | 183 | string | `"made in %.0f s"` | right |
| 131 | 183 | string | `"cached"` | right |
| 132 | 187 | string | `"PNWNAmet's kept accumulation is not what the code makes now: raise so_version, or if only the software "` | right: the R/ files move the key by themselves, so version or software are what is left |
| 133 | 188 | string | `"under it moved, set "` | right |
| 134 | 188 | string | `" aside"` | right |
| 135 | 192 | string | `"the accumulation is not the other functions': identity %.1e, join's area %.1e, depth %.1e"` | three values in the order named: right |
| 136 | 195 | string | `"the kept accumulation is the one made afresh, and the identity and the pairwise join hold"` | right |
| 137 | 199 | string | `"run"` | literal (argument, name, path, format or separator): used as written |
| 138 | 199 | string | `"period"` | literal (argument, name, path, format or separator): used as written |
| 139 | 199 | string | `"files_md5"` | literal (argument, name, path, format or separator): used as written |
| 140 | 199 | string | `"n"` | literal (argument, name, path, format or separator): used as written |
| 141 | 199 | string | `"made"` | literal (argument, name, path, format or separator): used as written |
| 142 | 199 | string | `"secs"` | literal (argument, name, path, format or separator): used as written |
| 143 | 200 | string | `" accumulations made"` | right |
| 144 | 200 | string | `", %.0f s each"` | right |
| 145 | 201 | string | `"; "` | literal (argument, name, path, format or separator): used as written |
| 146 | 201 | string | `" from the cache"` | right |
| 147 | 205-206 | comment | `# ---- to the segments, a run and period at a time ------------------------------------------------------ #...` | q_ann col 1, q_gauge all 13: right |
| 148 | 214 | comment | `# the months' volumes are the year's on every segment` | held on every segment with a value, against 1e-9 of the largest flow: right |
| 149 | 219 | string | `"mainflow_tree"` | literal (argument, name, path, format or separator): used as written |
| 150 | 222 | string | `" run-periods taken to the segments"` | right |
| 151 | 224 | comment | `# ---- the changes ----------------------------------------------------------------------------------------` | right |
| 152 | 229 | comment | `# a row a place, a column a model: the percent and the flow change of one pathway and period` | right |
| 153 | 234 | string | `"pct"` | literal (argument, name, path, format or separator): used as written |
| 154 | 234 | string | `"dq"` | literal (argument, name, path, format or separator): used as written |
| 155 | 239 | string | `"all up"` | literal (argument, name, path, format or separator): used as written |
| 156 | 239 | string | `"all down"` | literal (argument, name, path, format or separator): used as written |
| 157 | 239 | string | `"-"` | literal (argument, name, path, format or separator): used as written |
| 158 | 241 | string | `"-"` | literal (argument, name, path, format or separator): used as written |
| 159 | 241 | string | `"%+.*f"` | literal (argument, name, path, format or separator): used as written |
| 160 | 242 | string | `"%s(%s,%s)"` | literal (argument, name, path, format or separator): used as written |
| 161 | 244 | string | `"RCP 4.5"` | literal (argument, name, path, format or separator): used as written |
| 162 | 244 | string | `"RCP 8.5"` | literal (argument, name, path, format or separator): used as written |
| 163 | 254 | string | `"%s  %s not built: the period's files are not all cached"` | only when a run of that pathway lacks files; a base period cannot: right |
| 164 | 266 | string | `"%-8s %s  %s %7.3f%s %11.3f %10s %8s %8s %8s  %s"` | literal (argument, name, path, format or separator): used as written |
| 165 | 267 | string | `"*"` | literal (argument, name, path, format or separator): used as written |
| 166 | 267 | string | `" "` | literal (argument, name, path, format or separator): used as written |
| 167 | 271 | string | `"%-8s %s  %s %s"` | literal (argument, name, path, format or separator): used as written |
| 168 | 272 | string | `"%16s"` | literal (argument, name, path, format or separator): used as written |
| 169 | 275 | string | `"%s  %s %6s %9d %9d  %6s %s"` | literal (argument, name, path, format or separator): used as written |
| 170 | 276 | string | `"all up"` | literal (argument, name, path, format or separator): used as written |
| 171 | 276 | string | `"all down"` | literal (argument, name, path, format or separator): used as written |
| 172 | 277 | string | `"%5s"` | literal (argument, name, path, format or separator): used as written |
| 173 | 277 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 174 | 277 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 175 | 283 | string | `"%s  %s %9d %s %8.1f %8.1f"` | literal (argument, name, path, format or separator): used as written |
| 176 | 284 | string | `"%7s"` | literal (argument, name, path, format or separator): used as written |
| 177 | 284 | string | `" "` | literal (argument, name, path, format or separator): used as written |
| 178 | 284 | string | `"all up"` | literal (argument, name, path, format or separator): used as written |
| 179 | 285 | string | `"all down"` | literal (argument, name, path, format or separator): used as written |
| 180 | 286 | string | `"changes: "` | right |
| 181 | 286 | string | `" "` | literal (argument, name, path, format or separator): used as written |
| 182 | 289 | comment | `# ---- report ---------------------------------------------------------------------------------------------...` | right |
| 183 | 291 | string | `"requests logged: none"` | right |
| 184 | 293 | string | `"requests logged: %d, %d of them answered 200, %.1f GiB, %s to %s (<data root>/logs/385/%s)"` | right; 2136, 2136, 31.5 GiB recounted from the log |
| 185 | 294 | string | `"200"` | literal (argument, name, path, format or separator): used as written |
| 186 | 296 | string | `"value"` | literal (argument, name, path, format or separator): used as written |
| 187 | 297 | comment | `# one mask of cells for every run` | the code compares counts, the progress file records one mask read from the files: right |
| 188 | 298 | string | `","` | literal (argument, name, path, format or separator): used as written |
| 189 | 300 | string | `"# The Fraser's scenario flows from PCIC's gridded CMIP5 runs (#382)"` | right |
| 190 | 301 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 191 | 302 | string | `"wet commit %s; nothing here is published"` | right |
| 192 | 303 | string | `"definitions: scripts/scenario_output_lib.R. A change is within one run, against its own 1981-2010."` | right |
| 193 | 305 | string | `"polygons and irregular pairs: %d and %d, md5 %s"` | right |
| 194 | 306 | string | `"accumulation code: md5 %s, version %d"` | right |
| 195 | 308 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 196 | 309 | string | `"## Checks"` | right |
| 197 | 310 | string | `"each run's 1981-2010 files against rule 5's report (data/checks/scenario_basis):"` | right |
| 198 | 312 | string | `"the files after 2010: %d cached, each the size of a whole common or leap year's of 1981-2010 within 0.1 %%"` | so_hold_sizes(): right |
| 199 | 314 | string | `"PNWNAmet's accumulation made afresh: identical to the one kept"` | reached only if chk$same: right |
| 200 | 315 | string | `"PNWNAmet's annual flow by this accumulation (365 days, the total-area mean) against the pilot's wet acc:"` | right |
| 201 | 317 | string | `"covered mean x coverage against wet_upstream_mean()'s total mean, June, %d polygons: within %.0e (relative)"` | month = 6: right |
| 202 | 319 | string | `"the pairwise join over %s, %d polygons, area upstream and twelve depths: within %.0e (relative)"` | right |
| 203 | 321 | string | `"segments with a polygon in the Fraser: %d, the segment report's count for basin 100"` | stop at :110: right |
| 204 | 322 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 205 | 323 | string | `"## Runs and periods"` | right |
| 206 | 324 | string | `"run                       period     files  md5 of md5s"` | right |
| 207 | 325 | string | `"%-25s %s %5d  %s"` | literal (argument, name, path, format or separator): used as written |
| 208 | 326 | string | `"not built: files not all cached"` | right |
| 209 | 327 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 210 | 328 | string | `"## Segments"` | right |
| 211 | 329 | string | `"Of the segments, by run and period: with a value; with an annual flow of zero; scaled to the main-flow tre...` | right |
| 212 | 330 | string | `"(area_source mainflow_tree); off their polygon's own line, carrying its flow; under full coverage"` | right |
| 213 | 331 | string | `"run                       period        value     zero     tree  off line  part cover"` | right |
| 214 | 332 | string | `"%-25s %s %9.0f %8.0f %8.0f %9.0f %11.0f"` | literal (argument, name, path, format or separator): used as written |
| 215 | 333 | string | `"value"` | literal (argument, name, path, format or separator): used as written |
| 216 | 333 | string | `"zero"` | literal (argument, name, path, format or separator): used as written |
| 217 | 333 | string | `"tree"` | literal (argument, name, path, format or separator): used as written |
| 218 | 334 | string | `"off"` | literal (argument, name, path, format or separator): used as written |
| 219 | 334 | string | `"part"` | literal (argument, name, path, format or separator): used as written |
| 220 | 335 | string | `"segments measured further down their river: %d of the %d"` | 11,807 of 1,012,101: right (one has no value, so 11,806 in the table) |
| 221 | 336 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 222 | 337 | string | `"## Annual flow over the segments"` | right |
| 223 | 338 | string | `"The six models' median change in annual flow (percent) on each segment: its quantiles over the segments, a...` | right |
| 224 | 339 | string | `"share of segments (percent) where all six models agree in sign"` | right |
| 225 | 340 | string | `"pathway  period     segments      5%     25%     50%     75%     95%   all up all down"` | right |
| 226 | 342 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 227 | 343 | string | `"## At the %d gauges rule 5 scored"` | right |
| 228 | 344 | string | `"Median over the gauges of the six models' median change (percent): the year, the gauges where all six agre...` | right |
| 229 | 345 | string | `"sign, the year without the %d gauges more than 5 %% glacier (the CMIP5 runs carry no glacier model), and"` | glacier > 0.05: right |
| 230 | 347 | string | `"each month"` | right |
| 231 | 348 | string | `"pathway  period      year    all up  all down  no gl."` | right |
| 232 | 348 | string | `"%5s"` | literal (argument, name, path, format or separator): used as written |
| 233 | 348 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 234 | 350 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 235 | 351 | string | `"Each gauge: glacier share (* over 0.05), the six models' median 1981-2010 annual flow (m3/s), their median...` | base is the median of the pathway's six: right |
| 236 | 352 | string | `"in m3/s, and their median, lowest and highest change in percent"` | right |
| 237 | 353 | string | `"station  pathway  period    glacier   base m3/s  d m3/s    median   lowest  highest  sign"` | right |
| 238 | 355 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 239 | 356 | string | `"Each gauge by month: the six models' median(lowest,highest) change in percent"` | right |
| 240 | 357 | string | `"station  pathway  period    "` | right |
| 241 | 357 | string | `"%17s"` | literal (argument, name, path, format or separator): used as written |
| 242 | 357 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 243 | 359 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 244 | 360 | string | `"## What a published set would hold"` | right |
| 245 | 361 | string | `"Rows of 13 (the year and twelve months) for every segment with a value, off-line segments included:"` | right |
| 246 | 362 | string | `"each model's values, 12 runs: %s rows a period, %s for the four"` | n*13*12, n*13*48: right |
| 247 | 364 | string | `"the ensemble alone, one row a pathway: %s rows a period, %s for the four"` | n*13*2, n*13*8: right |
| 248 | 367 | string | `"%d of the %d runs and periods are not built; the counts assume the same cells hold values"` | right |
| 249 | 372 | string | `"wrote "` | right |

### 1b. scripts/scenario_output_lib.R

| # | line | kind | text (cut) | verdict |
|---|---|---|---|---|
| 1 | 1-24 | comment | `# The Fraser's scenario flows from PCIC's gridded CMIP5 runs (#382), for scripts/scenario_output.R; # teste...` | claims checked one by one: twelve runs, periods, 2070, depth, 365.25 and wet_month_days(), segment and case, off-line, change, ensemble, cache; 'before any value after 2010 was read': committed c97997bc 02:26 UTC, first request 02:33: right |
| 2 | 25 | comment | `# the fetch and its manners, parity_lines()` | right |
| 3 | 25 | string | `"scripts/scenario_basis_lib.R"` | literal (argument, name, path, format or separator): used as written |
| 4 | 26 | comment | `# sla_*, which segment_flow_lib.R needs` | segment_flow_lib.R says the same: right |
| 5 | 26 | string | `"scripts/segment_lut_area_lib.R"` | literal (argument, name, path, format or separator): used as written |
| 6 | 27 | comment | `# sfl_*` | right |
| 7 | 27 | string | `"scripts/segment_flow_lib.R"` | literal (argument, name, path, format or separator): used as written |
| 8 | 29-30 | comment | `# ---- the runs, the periods and their files ------------------------------------------------------- # scri...` | test 1 holds it: right |
| 9 | 31 | string | `"r1i1p1"` | literal (argument, name, path, format or separator): used as written |
| 10 | 31 | string | `"r1i1p1"` | literal (argument, name, path, format or separator): used as written |
| 11 | 31 | string | `"r2i1p1"` | literal (argument, name, path, format or separator): used as written |
| 12 | 31 | string | `"r1i1p1"` | literal (argument, name, path, format or separator): used as written |
| 13 | 32 | string | `"r1i1p1"` | literal (argument, name, path, format or separator): used as written |
| 14 | 32 | string | `"r3i1p1"` | literal (argument, name, path, format or separator): used as written |
| 15 | 33 | string | `"rcp45"` | literal (argument, name, path, format or separator): used as written |
| 16 | 33 | string | `"rcp85"` | literal (argument, name, path, format or separator): used as written |
| 17 | 35 | string | `"%s_%s_%s"` | literal (argument, name, path, format or separator): used as written |
| 18 | 36 | string | `"TPS_gridded_obs_init"` | literal (argument, name, path, format or separator): used as written |
| 19 | 39 | string | `"1981-2010"` | literal (argument, name, path, format or separator): used as written |
| 20 | 40 | string | `"RUNOFF"` | literal (argument, name, path, format or separator): used as written |
| 21 | 40 | string | `"BASEFLOW"` | literal (argument, name, path, format or separator): used as written |
| 22 | 41 | string | `"m%02d"` | literal (argument, name, path, format or separator): used as written |
| 23 | 43-44 | comment | `# The Fraser's box as scripts/scenario_basis.R works it out. A cached file is found by the box it was # ask...` | same SQL and margin; right |
| 24 | 46-48 | string | `"     SELECT ST_XMin(e) xmin, ST_YMin(e) ymin, ST_XMax(e) xmax, ST_YMax(e) ymax     FROM (SELECT ST_Extent(...` | literal (argument, name, path, format or separator): used as written |
| 25 | 49 | string | `"xmin"` | literal (argument, name, path, format or separator): used as written |
| 26 | 49 | string | `"xmax"` | literal (argument, name, path, format or separator): used as written |
| 27 | 49 | string | `"ymin"` | literal (argument, name, path, format or separator): used as written |
| 28 | 49 | string | `"ymax"` | literal (argument, name, path, format or separator): used as written |
| 29 | 49 | string | `"EPSG:3005"` | literal (argument, name, path, format or separator): used as written |
| 30 | 49 | string | `"EPSG:4326"` | literal (argument, name, path, format or separator): used as written |
| 31 | 53-55 | comment | `# The cached file of each year of a run and variable, NA where it is not cached; no request is made. # Call...` | gridded_cached() with a refusing base; after the install an uncached probe takes the lock: right |
| 32 | 57 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 33 | 60 | comment | `# Every one-year file of the twelve runs, each once, with its cached path or NA` | right, 2,856 |
| 34 | 68-69 | comment | `# The order the files are asked for: every run's last year first, so a run that stops short is known # in m...` | right |
| 35 | 74-75 | comment | `# Ask for each file of need in turn, by scripts/scenario_basis_lib.R's paced and logged reader. The # fir...` | gridded_fetch() retries, then stops: right |
| 36 | 79 | string | `"%H:%M:%S"` | literal (argument, name, path, format or separator): used as written |
| 37 | 79 | string | `" "` | literal (argument, name, path, format or separator): used as written |
| 38 | 79 | string | `" of "` | literal (argument, name, path, format or separator): used as written |
| 39 | 79 | string | `" files"` | right |
| 40 | 85-86 | comment | `# The sizes of a year's file, common years and leap years apart, from files known to be whole; and the # fi...` | 0.1 % against 0.274 %: right |
| 41 | 93 | string | `"leap"` | literal (argument, name, path, format or separator): used as written |
| 42 | 93 | string | `"common"` | literal (argument, name, path, format or separator): used as written |
| 43 | 97-99 | comment | `# Every cached file of need after 2010 is as long as a whole one, by the files of 1981-2010, which # rule...` | right |
| 44 | 106 | string | `" cached files are not the size of a whole year's: look at each, and remove it to have it "` | right |
| 45 | 107 | string | `"fetched again: "` | right |
| 46 | 107 | string | `", "` | literal (argument, name, path, format or separator): used as written |
| 47 | 112 | comment | `# ---- the accumulation ----------------------------------------------------------------------------` | right |
| 48 | 114 | string | `"RUNOFF"` | literal (argument, name, path, format or separator): used as written |
| 49 | 115 | string | `"BASEFLOW"` | literal (argument, name, path, format or separator): used as written |
| 50 | 119 | string | `"watershed_feature_id"` | literal (argument, name, path, format or separator): used as written |
| 51 | 119 | string | `"lon"` | literal (argument, name, path, format or separator): used as written |
| 52 | 119 | string | `"lat"` | literal (argument, name, path, format or separator): used as written |
| 53 | 119 | string | `"centroid"` | literal (argument, name, path, format or separator): used as written |
| 54 | 121 | string | `"watershed_feature_id"` | literal (argument, name, path, format or separator): used as written |
| 55 | 121 | string | `"coverage"` | literal (argument, name, path, format or separator): used as written |
| 56 | 121 | string | `"upstream_area_m2"` | literal (argument, name, path, format or separator): used as written |
| 57 | 124-125 | comment | `# One run and period: a row per polygon of ws (wet_ws_fetch()), the twelve months' depths in mm, the # sh...` | right |
| 58 | 128-129 | comment | `# The largest relative difference between one month's covered mean times coverage and # wet_upstream_mean()...` | right |
| 59 | 131 | string | `"watershed_feature_id"` | literal (argument, name, path, format or separator): used as written |
| 60 | 131 | string | `"lon"` | literal (argument, name, path, format or separator): used as written |
| 61 | 131 | string | `"lat"` | literal (argument, name, path, format or separator): used as written |
| 62 | 131 | string | `"centroid"` | literal (argument, name, path, format or separator): used as written |
| 63 | 132 | string | `"total"` | literal (argument, name, path, format or separator): used as written |
| 64 | 135 | string | `"one function has no value where the other has one"` | right |
| 65 | 139 | comment | `# the largest \|a - b\| over the larger of the two, 0 where both are 0` | right |
| 66 | 142 | string | `"nothing to compare"` | right |
| 67 | 146-147 | comment | `# The slow pairwise join (wet_upstream_pairs(), one watershed group) against the accumulation: the # larges...` | right |
| 68 | 149 | string | `"watershed_feature_id"` | literal (argument, name, path, format or separator): used as written |
| 69 | 149 | string | `"lon"` | literal (argument, name, path, format or separator): used as written |
| 70 | 149 | string | `"lat"` | literal (argument, name, path, format or separator): used as written |
| 71 | 149 | string | `"centroid"` | literal (argument, name, path, format or separator): used as written |
| 72 | 151 | string | `"the join reaches a polygon outside the basin"` | right |
| 73 | 157 | string | `"w"` | literal (argument, name, path, format or separator): used as written |
| 74 | 158 | string | `"w"` | literal (argument, name, path, format or separator): used as written |
| 75 | 161 | string | `"the join has no value where the accumulation has one, or the other way"` | right |
| 76 | 163 | string | `"area"` | literal (argument, name, path, format or separator): used as written |
| 77 | 166-170 | comment | `# ---- the accumulations' cache -------------------------------------------------------------------- # An a...` | files, polygons, pairs, R/ files, version; run and period too; test derives the files: right |
| 78 | 172 | string | `"R"` | literal (argument, name, path, format or separator): used as written |
| 79 | 172 | string | `"wet_pcic_fetch.R"` | literal (argument, name, path, format or separator): used as written |
| 80 | 172 | string | `"wet_pcic_index.R"` | literal (argument, name, path, format or separator): used as written |
| 81 | 172 | string | `"wet_pcic_monthly.R"` | literal (argument, name, path, format or separator): used as written |
| 82 | 172 | string | `"wet_pcic_url.R"` | literal (argument, name, path, format or separator): used as written |
| 83 | 173 | string | `"wet_runoff_monthly.R"` | literal (argument, name, path, format or separator): used as written |
| 84 | 173 | string | `"wet_upstream_means.R"` | literal (argument, name, path, format or separator): used as written |
| 85 | 173 | string | `"wet_upstream_sums.R"` | literal (argument, name, path, format or separator): used as written |
| 86 | 174 | string | `"wet_ws_sample.R"` | literal (argument, name, path, format or separator): used as written |
| 87 | 177 | comment | `# rule 5's name for a set of files: the md5 over their sorted md5s` | scenario_basis.R:260: right |
| 88 | 179 | string | `"a file is not cached"` | right |
| 89 | 183 | string | `"%.17g"` | literal (argument, name, path, format or separator): used as written |
| 90 | 188 | string | `"version"` | literal (argument, name, path, format or separator): used as written |
| 91 | 191 | comment | `# list(d, key, files_md5, made): the accumulation read from the cache, or made by make() and kept` | fields right |
| 92 | 195 | string | `"%s_%s_%s.rds"` | literal (argument, name, path, format or separator): used as written |
| 93 | 199 | string | `".rds"` | literal (argument, name, path, format or separator): used as written |
| 94 | 202 | string | `"could not move "` | right |
| 95 | 202 | string | `" into place"` | right |
| 96 | 205 | string | `" was made from other inputs than its name says"` | right |
| 97 | 209-211 | comment | `# ---- polygons to segments ------------------------------------------------------------------------ # One ...` | right |
| 98 | 214 | string | `" segments' polygon is not in the accumulation"` | right |
| 99 | 225 | comment | `# a period's flow against the same run's baseline: the difference, and it as a percent` | right |
| 100 | 227 | string | `"two sets of different length"` | right |
| 101 | 234 | comment | `# x: a row a place, a column a model. A row short of a model has no statistic.` | right |
| 102 | 237 | comment | `# each row sorted, its NAs last` | order() puts NA last: right |
| 103 | 242-244 | comment | `# ---- the references outside the build ------------------------------------------------------------ # lin...` | right |
| 104 | 246 | comment | `# a run's 1981-2010 files are the ones rule 5 read` | right |
| 105 | 249 | string | `"PNWNAmet gridded files (%s, %d one-year files): md5 of md5s %s"` | equals rule 5's line: right |
| 106 | 251 | string | `"  %s: %d one-year files, md5 of md5s %s"` | equals rule 5's line: right |
| 107 | 253 | string | `"'s 1981-2010 files are not the ones rule 5's report names"` | right |
| 108 | 254 | string | `"  %-24s %d one-year files, md5 of md5s %s: rule 5's"` | right |
| 109 | 257-258 | comment | `# the main-flow tree, the lookup and the segments measured further down their river are the ones the # publ...` | right |
| 110 | 263 | string | `"this database is not the one the published flow tables were built on; not the segment report's: "` | right |
| 111 | 264 | string | `"; "` | literal (argument, name, path, format or separator): used as written |
| 112 | 269 | comment | `# the segment report's count of a basin's segments, from its "By basin" table` | right |
| 113 | 271 | string | `"^## By basin"` | literal (argument, name, path, format or separator): used as written |
| 114 | 273 | string | `"^"` | literal (argument, name, path, format or separator): used as written |
| 115 | 273 | string | `" +[0-9]"` | literal (argument, name, path, format or separator): used as written |
| 116 | 274 | string | `"the segment report has no one row for basin "` | right |
| 117 | 275 | string | `" +"` | literal (argument, name, path, format or separator): used as written |
| 118 | 278 | comment | `# the gauge bundle is the one rule 5 read` | right |
| 119 | 280 | string | `"bundle: inst/vignette-data/monthly_values.rds md5"` | equals the report's line: right |
| 120 | 281 | string | `"the gauge bundle is not the one rule 5's report names on its bundle line"` | right |
| 121 | 286-287 | comment | `# rule 5's gauges and the glacier share of the area above each, from its table of PNWNAmet at each # gauge,...` | right |
| 122 | 289 | string | `"^station +area ratio +glacier "` | literal (argument, name, path, format or separator): used as written |
| 123 | 290 | string | `"^gauges: [0-9]+ Fraser gauges "` | literal (argument, name, path, format or separator): used as written |
| 124 | 291 | string | `"^gauges: ([0-9]+) .*$"` | literal (argument, name, path, format or separator): used as written |
| 125 | 291 | string | `"\\1"` | literal (argument, name, path, format or separator): used as written |
| 126 | 294 | string | `"^[0-9]{2}[A-Z]{2}[0-9]{3} "` | literal (argument, name, path, format or separator): used as written |
| 127 | 295 | string | `" gauges in rule 5's table, "` | right |
| 128 | 295 | string | `" on its gauges line"` | right |
| 129 | 296 | string | `" +"` | literal (argument, name, path, format or separator): used as written |
| 130 | 297 | string | `""` | literal (argument, name, path, format or separator): used as written |
| 131 | 297 | string | `""` | literal (argument, name, path, format or separator): used as written |

### 1c. Test names (tests/testthat/test-scenario_output_lib.R)

| line | name (cut) | does the body show it? |
|---|---|---|
| 34 | the six models and their members are scenario_basis.R's | yes, parsed from the script |
| 47 | so_need() names 2,856 files, 2,136 after 2010, 2070 once | yes; also the fetch order |
| 96 | so_depths() is a hand sum over the covered upstream area | yes |
| 115 | covered mean x coverage is wet_upstream_mean()'s total, a wrong one is seen | yes |
| 132 | the pairwise oracle gives the same depths, a wrong one is seen | yes, area too |
| 154 | so_cache() makes once, and again when what it rests on moves | yes: the polygons and the files; code is line 182's |
| 182 | the key moves with the version and the code, not a comment | yes |
| 204 | the code in the key is every file of R/ reached | yes, from the three functions the lib calls |
| 214 | a segment takes its polygon's depth, and the tree's area in the case | yes |
| 245 | a change is a period less the baseline, NA on zero | yes |
| 253 | the ensemble on an odd and an even count | yes |
| 266 | each run's 1981-2010 files are held to rule 5's report | yes: one run and PNWNAmet refused when changed, every run's line present |
| 283 | the tree, the lookup and the case are held ..., and so is the count | the three yes; **the count is only read** (finding 2) |
| 297 | the bundle and the gauges are rule 5's | yes |
| 312 | the pilot's parity refuses a site changed by one character | yes |
| 323 | so_fetch() asks for each file once by the paced transport and logs it | **no transport and no log in it** (finding 2) |
| 337 | so_sizes() reads the bands ... | **no such function** (finding 1) |

(17 `test_that()` blocks in all; three do not match their names.)

Test comments, 21 blocks: right, line 64-66 read loosely (it calls polygons 1 and 2 the main stem and then puts 4 on it too; the codes below it are plain).

### 2. Sentences HEAD changed, and their other copies

| # | sentence | source | other copies | verdict |
|---|---|---|---|---|
| 1 | progress.md:107, PNWNAmet at four of the pilot's six sites | sites csv, six rows; report, four lines | task_plan.md:28, :56, :101; `scenario_output.R`:113, :182; pcic_scenarios.md:57, :78; pcic_channel_scale.md:94 | right, all agree |
| 2 | task_plan.md:28 | as 1 | as 1 | right |
| 3 | task_plan.md:56 | as 1 | as 1 | right |
| 4 | task_plan.md:101 | as 1 | as 1 | right |
| 5 | pcic_scenarios.md:92, a median gap of 14 to 30 points | recount from one-decimal cells: 13.8, 15.2, 19.2, 16.9, 20.6, 30.5; round 4's raw value for the last is 30.47 | :94, 14 and 17 | right |
| 6 | `scenario_output.R`:14-16, a later run and period not cached reads "not built" | lines 77-80, 135, 253 | CLAUDE.md:29; task_plan.md:52 (the refusal is its next sentence) | right |
| 7 | the same, a missing file of 1981-2010 stops the build | line 77 | CLAUDE.md:29 | right |
| 8 | the same, 2099 first; a cached file is not asked again | `so_fetch_order()`, `todo` | progress.md:108 | right |
| 9 | `scenario_output.R`:113 | as 1 | as 1 | right |
| 10 | `scenario_output.R`:182, the message | as 1 | the two build logs hold the older wording; they are records | right |
| 11 | the commit message: every remaining copy | a search for "four" near site, Fraser, pilot or flow in the scripts, tests, reports, research, CLAUDE.md, NEWS.md and the plan files, and in the three issues | none left | right |

### 3. The build's facts, everywhere they stand

RS is research/pcic_scenarios.md, PH research/pcic_hydrology.md, P planning/active/progress.md, AR the draft archive README, SO and SL the two scripts, R the report.

| fact | value and source | copies | agree? |
|---|---|---|---|
| runs | 12: six models, two pathways (`so_runs`) | CLAUDE.md:29, :112; NEWS.md:3; RS:76; SL:5; #382; #398; AR | yes |
| periods, 2070 in two | `so_periods` | CLAUDE.md:29; NEWS.md; RS:76, :101; SO:1-2; SL:7-8; #382; #398; AR | yes |
| later files | 2,136 (log and sizes recounted) | R; PH:68; P:111; AR; test:47; #385 | yes |
| files in all, base files | 2,856; 720 and PNWNAmet's 60 | SO:19-22; SL:44; P; R (12 and one lines of 60) | yes |
| requests, answers | 2,136, all 200, one a file (recounted) | R; PH:68; P:111; AR | yes |
| bytes | 31.48 GiB | R, PH, P, AR: 31.5 | yes |
| hours | 7.789 | P and AR 7.79; PH 7.8 | yes |
| start and end | 02:33:32Z to 10:20:53Z | R; P; AR | yes |
| wait between requests | at least 10 s after the last one ended; the log's smallest step is 11 s | CLAUDE.md:112; PH:65; fwapg_mad_method.md:80; SO:11; P:111; AR; #382; #399 | yes |
| file sizes | 15,815,428-15,815,700 and 15,858,732-15,859,004 (recounted over all 2,856) | P:111 | yes |
| polygons, irregular pairs | 644,710; 676,496 | R; RS:76; P:107; AR | yes |
| segments | 1,012,101 | R; RS:76; P:107; #398; AR; test:293 | yes |
| segments scaled | 11,806 with a value, of 11,807 in the case | R (both); RS:76 | yes |
| part cover, off line, no value | 5,239; 12,248; 102 | R; RS:102; #398 (5,239) | yes |
| sites compared | four of six | section 2 | yes |
| what stops the build, what reads "not built" | section 2, rows 6 and 7 | SO; CLAUDE.md:29; P | yes |
| what the cache key covers | run, period, files' md5, polygons and pairs, `so_code_files`, `so_version` | CLAUDE.md:29; SL:167-170; task_plan.md | yes (`so_depths()` is `so_monthly()` then `so_accumulate()`) |
| the 1e-9 checks | June at every polygon; SALR, 4,587 polygons, twelve months; PNWNAmet | R; RS:78; P:107; AR; SO:153-154 | yes |
| two builds identical | full_1, full_2 and the tracked report compared byte for byte: the same | CLAUDE.md:29; RS:3; P:112; AR; SO:26 | yes |
| year and month changes | recount over the 73 gauges: +11.5, +177, -56, and all 78 cells of the table | R; NEWS.md; RS:12, :81-88, :93; AR | yes |
| sign, glacier and Chilko River figures | recount: 19, 22, 17 and 5, 7, 2; 71 or more, 67, 64, 47, 59; 11 gauges, 2 to 5 rise; -10.0 to -28.1 | RS:91-95 | yes |
| rows of a published set | 157,871,844; 631,487,376; 26,311,974; 105,247,896 (worked out again) | R; RS:104; #398; AR | yes |

Outside the build, in the same bodies: #382's 0.031, 0.030, -0.009, 0.067 and 62 mm, and #399's 48,716 and 14,577, are the scenario basis report's.

### 3b. The draft archive README

| claim | source | verdict |
|---|---|---|
| Outcome: the flows, periods, runs, segments | R | right |
| Outcome: "checked against the pilot, rule 5, the published flow tables and a second way of summing" | R; `so_hold_inputs()`, `so_basin_segments()` | **wider than the checks (finding 3)** |
| nothing published, no function changed | no file under `R/` in the branch's diff | right |
| the pieces: #398, #399, fwapg#70 | the bodies | right |
| where the findings are | RS and PH sections exist | right |
| the fetch | log, recounted | right |
| the checks and the four flows | R | right |
| two other ways within 1e-9 | R | right |
| the flows, 11.5, 177, 56 % | recount | right |
| the size of a published set | R | right |
| 36 accumulations in 31 minutes, six at a time | build_full_1.log, 03:39:39 to 04:10:23 | right |
| a rebuild in 24 minutes | build_full_2.log ends 04:42:06, the first build's end is 04:18:16 | right |
| wrong turn: the baseline before the first review | 19:31 log, 0a04cb27 at 19:42 | right |
| wrong turn: sizes written and tested, not called | c97997bc: only the lib and the test name them | right |
| wrong turn: the no-RUNOFF count | P:111 | consistent |
| wrong turn: the printed -0 | `pc()` adds 0, so an exact zero prints +0 | right |
| evidence and owed | the fetch logs are in the main checkout; the build logs are still in the worktree, which "Owed" says; the review section is still a placeholder | right |

## Findings

- **[severity: fragile]** tests/testthat/test-scenario_output_lib.R:337 — the test is named "so_sizes() reads the common and leap years' bands ...", and no function `so_sizes()` exists or has existed on the branch. The body tests `so_size_bands()`, `so_size_out()`, `so_hold_sizes()` and `so_leap()`. A search for the name finds nothing, and the name leaves out the one use the build makes of them, that a later file cut short stops it. Not a sentence an earlier round reworded: round 1's fix added `so_hold_sizes()` to the body and left the name.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** tests/testthat/test-scenario_output_lib.R:323 — the test is named "so_fetch() asks for each file once by the paced transport and logs it", but its body replaces `gridded_fetch()`, which is where the paced transport and the log are, with a stub. It shows the order, one call a file and the stop at the first failure; it would pass with no pause, lock or log. Those are shown in `tests/testthat/test-scenario_basis_lib.R` (:56, :76, :86, :103), so nothing is untested, but the name claims it here. The name at :283 is wide the same way: "and so is the count" is said to be held to the segment report, and the body only reads the count (`so_basin_segments()`); the comparison is `scripts/scenario_output.R`:110, which no test reaches.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** the archive README, "Outcome" (a draft, not yet in the tree) — the flows are said to be "checked against the pilot, rule 5, the published flow tables and a second way of summing". No flow is compared with a published one: the build holds the main-flow tree, the lookup, the segments further down their river and the segment count to the published tables' report. research/pcic_scenarios.md:78 says it that way. The same sentence has one second way of summing where "Measurement" and the report have two. Something like "built on the published flow tables' segments and areas, and checked against the pilot, rule 5's files and two other ways of summing" is what was done.
  - **Rule:** code-check.md "A proxy is not the property"

No finding is inside an earlier round's fix: every sentence HEAD changed holds, and no other copy of those facts keeps the old words.
