# Code-check round 5 for #240 (branch diff against origin/main, at c9717629)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the opening prose of all 14 H3s under `## Mechanisms` (table rows and evidence skipped); the stand-alone rules from the index only.
- code-check-r.md: no heading read past the index line. Round 4's fixes change only comments, prose and one `cat()` string, and rounds 1 to 4 read the headings the code touches.
- code-check-shell.md: no heading read past the index line (the diff has no shell).
- code-check-spatial.md: no heading read past the index line (no spatial code changed since round 1).

No file in the checkout or under the data root was edited, and no request was made. The probes were read-only:

- both fetch logs (`logs/168/channel_scale_fetch.tsv`, `logs/240/channel_temp_fetch.tsv`) and the dry-run log;
- md5s of the cached listings and NetCDFs;
- `parse()` of `scripts/channel_temp_compare.R`.

The tests were not rerun. c9717629 changes no code a test reaches, and no test matches the dry-run strings.

## Round 4's fixes

| Fix | Verdict |
|---|---|
| The dry run is called an estimate erring both ways (compare header, dry-run message, CLAUDE.md, pcic_hydrology.md) | holds on the direction of each error. The code counts an unlisted outlet in every run the listed outlets name (`has <- !s %in% names(li_known) \|\| ...`), and `bulk_plan()` counts one request per uncached batch, so halving goes uncounted. The block's own comment, "an upper bound", now describes only the unlisted-outlet term, which is true of that term (adding ids never lowers the batch count). |
| "#240's said 143 (one TaiESM1 batch at the coast …)" | holds. The dry log plans TaiESM1 in 7 batches. The fetch asked 6 base batches, with no `b7_0fd7bc955369` (the 61-outlet BCCOAST batch). |
| "the fetch made 225, 40 of them 422s from halving and 3 one batch asked again" | **does not hold** (finding 1) |
| pilot: 2,347 to `/hydromosaic`, two more to `/chyp` | holds. The log has 2,349 rows: 2 `portal` rows (`index.html` and `index-Go8VRv5T.js`) and 2,347 listing or series rows. The pilot's code sends these to `/hydromosaic/outlets/…` and `/hydromosaic/bulk-downloads` (lines 318 and 388). |
| pilot: 842 MiB | holds (841.9985 MiB over the 2,347 rows; 842.6 with the portal rows) |
| pilot: 74 minutes | holds as a span, 01:52:14 to 03:06:34 UTC = 74.3 min. "Back to back" does not hold (finding 2). |
| pilot: 1,754 422s, split 1,260 + 494 | holds (all 1,754 are hydromosaic rows; 593 answered 200) |
| robots.txt re-read: "one `curl -A wet` of `/robots.txt`" | holds as a named producer, which is the fix round 4 offered. Its output is recorded nowhere (findings.md, progress.md and `logs/240/` hold no copy), and it was not re-derived here, because doing so needs a request. The header's "Produced by" still names only the 2026-11-25 commands. |
| robots table row: the `/hydromosaic` readers | holds. The pilot, fwapg's crosswalk job and `scripts/channel_scale_lib.R`, through its callers `channel_temp_compare.R` and `scenario_basis.R` under `WET_SCENARIO_FETCH`. |

## (a) Every token, count and md5 the report prints

| Line | Computed from | Verdict |
|---|---|---|
| `rule:` 80e61738, 07:20:01 UTC | git `%ct` | unchanged since round 4 ✓ |
| `first fetch:` 13:29:34 UTC | min of the 240 log's `utc` | ✓ (first log row) |
| `code commit:` da471578 | `git log -1` over the code paths | stale at HEAD: c9717629 touched `scripts/channel_temp_compare.R`. This is the expected change from the rerun now writing the report; it is not a finding. |
| `baseline:`, `inputs`, `gsdd` | the tracked baseline report | unchanged ✓ |
| crosswalk 34ba430d…, weights af0b8686…, areas ed8f306b… | fwapg and the area rds | round 4 recomputed these; no input changed ✓ |
| listings: 168, md5 of md5s 842d9b9a560768a8483c8520b63adcbf | sorted hex md5s, one per line | ✓ recomputed; 168 files |
| bulk files: 109, md5 of md5s 5fed7531530da55ef42a91c4da56f1c8 | same | ✓ recomputed; 109 `.nc`, 0 `.nc.bad` |
| time-noted 1; listings after 2100: 61 | cache | unchanged ✓ |
| `requests logged: 225 (200 x 185, 422 x 40), 516.9 MiB, 17.3 minutes` | log; the minutes are `sum(secs)/60`, so transfer time (the wall span is 62.4 min) | ✓ recomputed (17.31 min, 516.91 MiB) |
| `PCIC access:` | a literal | true today ✓ |
| counts, domains, pools, breakdowns | unchanged code | as round 4 ✓ |

## (b) Values identified by a derived string or position

| Where | Identified by | Verdict |
|---|---|---|
| everything in round 4's table | as round 4 | no code changed since; holds |
| the dry run's printed total | the label "an estimate erring both ways" | holds |
| pcic_hydrology.md's "40 … from halving" | the 422 code as a stand-in for "caused by halving" | **finding 1**: 10 of the 40 422s answered an original batch |
| pcic_hydrology.md's pilot minutes | first-to-last timestamp as a stand-in for "back to back" | **finding 2** |

## (c) Every sentence the diff wrote or changed (c9717629, and round 4's targets)

| Claim (file) | Checked against | Verdict |
|---|---|---|
| CLAUDE.md compare bullet: "prints an estimate … (an outlet not yet listed counted in every run, a batch halved on a 422 not counted again)" | dry-run code | ✓ |
| compare header lines 13–17: "errs both ways …" | dry-run code | ✓ |
| dry-run message "(one each; a batch of unknown domain may be halved on a 422 and ask again; …)" | `bulk_plan()`; the one batch that 422'd in the fetch (`b5_cc57446aec0b`, 5 outlets) is the dry run's one unknown-domain batch per run | ✓ |
| dry-run total line "requests, an estimate erring both ways" | code | ✓ |
| pcic_hydrology.md Access line: re-read named | no recorded output | named; output not recorded (see the round 4 table) |
| pcic_hydrology.md robots row: readers since #240 | grep of `hydromosaic` and the lib's callers | ✓ |
| pcic_hydrology.md decisions bullet: dry run, estimate, what it counts | code | ✓ |
| pcic_hydrology.md decisions bullet: "#240's said 143 (one TaiESM1 batch at the coast …)" | dry log, fetch log | ✓ |
| pcic_hydrology.md decisions bullet: "the fetch made 225, 40 of them 422s from halving and 3 one batch asked again" | fetch log | **✗ finding 1** |
| pcic_hydrology.md answers bullet: 2,347 to `/hydromosaic`, 842 MiB, two to `/chyp` | pilot log | ✓ |
| pcic_hydrology.md answers bullet: "74 minutes, back to back" | pilot log | **✗ finding 2** |
| pcic_channel_scale.md Cost bullet: 225 (185 / 40), 516.9 MiB, 3 of the 200s one Columbia batch asked again | fetch log: `b5_3946c2e4ab3f` asked 4 times under PNWNAmet, each answered 200 | ✓ (consistent with the decisions bullet's "3") |

## Findings

- **[severity: fragile]** research/pcic_hydrology.md:64, the decisions bullet: "the fetch made 225, 40 of them 422s from halving and 3 one batch asked again". The fetch log does not support this attribution, and the sentence does not reconcile the dry run's 143 with the 225 it sets it beside.
  - The 422s: in every run the first 422 answers the unhalved unknown-domain batch `b5_cc57446aec0b` (5 outlets). That batch is one of the 7 the dry run counted, so it is among the 143. Only the other three 422s per run answered halves (`b5_188fa9ff5d99`, `b5_0c2184b1fa04`, `b5_778220deb843`). So 30 of the 40 come from halving, and 10 do not.
  - The added requests: halving added 8 requests per run, 80 in all (30 answered 422, 50 answered 200). Round 4's own finding gave this figure ("halving added 80 requests").
  - The log reconciles as 73 listings + 69 base batches (TaiESM1 6, the other nine runs 7 each) + 80 from halving + 3 asked again = 225.
  - The parts the sentence names come to 143 − 1 + 40 + 3 = 185. That leaves the 40 halves that answered 200 unaccounted for, and attributes 10 original-batch 422s to halving.
  - This is round 4's mechanism again, in round 4's fix: a figure (the log's `422 x 40`) is attributed to a cause it was not counted on.
  - Fix: write "the fetch made 225: 142 the dry run's batches would have, 80 from halving one 5-outlet batch per run (40 of the 225 answered 422), and 3 one batch asked again".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (an attribution widened past the population it was counted on).

- **[severity: fragile]** research/pcic_hydrology.md:65, the answers bullet: "The channel-scale pilot's 2,347 requests to `/hydromosaic` on 2026-11-23 (74 minutes, back to back, 842 MiB …)". The 74 is the span from the first `/hydromosaic` row (01:52:14) to the last (03:06:34). The requests were not back to back across it.
  - The log shows six bursts: 947 requests over 39.6 minutes, then five bursts of 280 requests over about 1.8 minutes each.
  - Five pauses separate the bursts: about 2.6, 2.6, 3.9, 2.0 and 14.6 minutes of idle time, 25.6 minutes in all. The summed transfer time is 41.9 minutes.
  - The sentence supports the owner's question about being locked out, so the shape of the load matters. The heaviest load PCIC met without a 429 was 280 requests (mostly fast 422s) in under 2 minutes, and 947 requests over 40 minutes. It was not 2,347 requests sustained over 74 minutes.
  - The same files also mix two kinds of minutes. The 240 report's "17.3 minutes" is `sum(secs)` (transfer time), and pcic_channel_scale.md's pilot cost ("35 minutes of transfer") is transfer time too. Only this sentence uses a wall-clock span.
  - Fix: write "over 74 minutes in six bursts, the longest 947 requests in 40 minutes, the rest 280 in about 2 minutes each; 42 minutes of transfer".
  - **Rule:** none (round 2's mechanism: one word for unlike statistics).

No security issue. The request path (fetch switch, `.bad` refused before any request, lock, pacing, 429/503 waits, `bulk_unlogged()`) is unchanged since round 4. Every md5 and count the report prints that round 4 had not already recomputed was recomputed here, and matches.

index, diff and changed files read from file
