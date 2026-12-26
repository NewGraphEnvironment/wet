# Review round 1, #384

## Checklist read

- `code-check.md`: the prose of all fourteen H3s under "Mechanisms" (table rows skipped), and "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "\"Public bucket\" ≠ listable: GetObject vs ListBucket"; the other 21 H3s not read beyond the index.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; the other 101 not read beyond the index.
- `code-check-r.md`: index only, 138 headings not read in full (the diff holds no R).
- `code-check-shell.md`: index only, 77 headings not read in full (the only shell in the diff is the generated Resume block).
- `code-check-python.md`: index only (the diff uses no Python).

index, diff and changed files read from file.

## Findings

- **[severity: bug]** planning/backlog.md:1708-1709 (the same sentence in the umbrella, issue #385, and in planning/active/findings.md's drafted copies) — "The rest needs fwapg's crosswalk job run for up to 18 runs, about 17 GiB and 13 hours of transfer each" gives the job a time that is not the job's. The source, `research/pcic_channel_scale.md:93`, says 13 hours is wet's own pace "one request at a time" (35 minutes for 2,194 series, scaled to 48,688), and that "fwapg's job fetches three batches at once, and its research puts a CMIP6 run's fetch at about 1.5 h". #382 keeps the condition ("13 hours of transfer each, one request at a time"); this text drops it, and its next sentence says the job reads three batches at once, so the two sentences describe different ways of reading. It matters because how the job reads PCIC is one of the owner's gate decisions: over 18 runs the choice is about 27 hours as the job stands against about 234 hours one request at a time, and the text shows the second figure as the cost of the first. Fix: say "about 17 GiB each, 13 hours of transfer one request at a time (about 1.5 hours as the job fetches now)", in the backlog and in #385.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Probed and found to hold

- **Counts:** 39 open issues (40 now, with #385); all placed; 14 in batches, 20 singles, 4 umbrellas and #384. PRs #381 and #383 merged; PR #337 open, last changed 2026-12-15, in conflict; move 50 claimed.
- **Cache:** 720 CMIP5 files on disk, 10.61 GiB; 89 years by two variables by 12 runs is 2,136 files, 31.5 GiB at the same mean size. The cached box covers the whole Fraser.
- **Scenario report:** 14,577 coast outlets for TaiESM1 in both pathways and none elsewhere; 16 of 18 runs whole; both Fraser verdicts pass.
- **17 GiB and 13 hours** follow from the pilot's figures, at one request at a time (the finding above). 33 GB is the publish report's 33.35 GB.
- **Loader and reader:** `wet_db_load()` stops on two picked rows per segment and month in a scenario; `wet_segment_monthly()` stops on a second row for a source, segment and month, asks for both sources by default, and stops where a scenario lacks one.
- **crate 0.27.0's `segment_monthly`:** several periods in a projection partition, one `pick` per segment, month and scenario, no RCP pathway, two sources.
- **Publish script:** empties the local tree at each build and writes `scenario=historical`; the digest covers every part; new scripts stop the build unless `scripts/discharge_publish_own.R` lists them. A separate tree needs its own ID, and only `discharge/*` is recorded as open.
- **Code lists:** the air and catchment lists and PR #337's cache key hold the files the section names.
- **fwapg's job, on its working branch:** takes a model, a scenario and years; three batches at once, no pause except after a failed try, no lock; stops above 100 outlets with no series; its host's robots.txt refuses every agent (read today).
- **Peer repositories:** the fork's open question and cd's exploration say what the text says; nothing open for running the CMIP6 runs; crate has none.
- **Touches:** every path not marked new exists and every path marked new does not. Open batches sharing a file: 64 (ordered), and those of moves 44 and 45 on `CLAUDE.md`, with `research/README.md` for 45 alone, as #385 says.
- **Agreement:** section 65's text, Touches and gate equal #385's word for word; the Moves and Order rows have their tables' column counts, and agree with both on the wait, the member, the lane and the umbrella. The Order row's "a new dataset" stands for two of the gate's three storage choices.
- **Private text:** none found (home paths, host names, private repository names).
