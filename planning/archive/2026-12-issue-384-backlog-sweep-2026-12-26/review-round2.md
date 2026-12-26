# Review round 2, #384

## Checklist read

- `code-check.md`: the prose of all fourteen H3s under "Mechanisms" (table rows and evidence blocks skipped), and "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "\"Public bucket\" ≠ listable: GetObject vs ListBucket"; the other H3s not read beyond the index.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place"; the others not read beyond the index.
- `code-check-r.md`: index only (the diff holds no R).
- `code-check-shell.md`: index only (the only shell in the diff is the generated Resume block).
- `code-check-python.md`: index only (the diff uses no Python).

index, diff and changed files read from file.

## Clean

No issues found.

Probed, each from its source:

- **Transfer cost (the sentence round 1 changed), in section 65, #385 and the "#382's numbers" bullet:** `research/pcic_channel_scale.md` gives 17 GiB and 13 hours for one whole run at one request at a time, and about 1.5 hours as fwapg's job fetches. The pilot's figures scale to 17.3 GiB and 12.9 hours, and the fork's own research says roughly 1.5 hours for a full run. The three places agree. All the figures are per run, which the sentence's "each" carries.
- **Counts:** 40 issues open, the 39 frozen and #385. 14 in batches, 20 singles, 4 umbrellas and #384. PRs #381 and #383 merged. PR #337 open, last changed 2026-12-15, in conflict. Move 50 is claimed, its branch holding a parked plan and no build.
- **CMIP5 cache:** 720 files, 60 for each of 12 runs, 10.61 GiB; 89 years by two variables by 12 runs is 2,136 files, 31.5 GiB at the same size.
- **Scenario report:** 16 of 18 runs whole; TaiESM1's two lack 14,577 outlets, all on the coast.
- **Loader and reader code:** the loader stops on two default rows for a segment and month in a scenario; the reader stops on a second row for a source, segment and month, asks for both sources by default, and stops where a scenario lacks one.
- **crate 0.27.0's `segment_monthly`:** several periods in a projection partition, one `pick` per segment, month and scenario, three scenario names with no RCP pathway, two sources.
- **Publish code:** the build empties the local tree and writes `scenario=historical`; the manifest is rewritten whole from one tree; 33.35 GB; a new script stops the build until the exclusion list names it.
- **Code lists:** the air and catchment trees' lists and PR #337's inputs key hold the files the section names.
- **fwapg's job, on its working branch:** takes a model, a scenario and years; three batches at once, waiting only after a failed try, no lock; stops above 100 outlets with no series. Its host's robots.txt, read today, refuses every agent.
- **Peer issues:** the fork's open question depends on gridded runoff for the CMIP6 runs, as the text says; cd's exploration asks to share names, periods and models; crate has none open on scenarios.
- **Touches:** every path marked new is absent and every other path exists. Open batches sharing a file are 64 (ordered), 52, 53 and 54 on `CLAUDE.md`, and 54 also on `research/README.md`, as #385 says. PR #337 shares `CLAUDE.md` alone.
- **Structure and copies:** the Moves and Order rows have their tables' column counts; the carry line has its neighbours' form; section 65's three paragraphs, Touches and gate match #385's text; the diff removes no line from `planning/backlog.md`.
- **Private text:** none found in the added lines (home paths, host names, private repository names).
