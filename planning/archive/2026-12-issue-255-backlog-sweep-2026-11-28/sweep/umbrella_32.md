Title: Backlog move 32: Catchment traits per segment

**If we do it:** a model fitted at stations can be run at every reach, because the traits it reads and the point it predicts at exist there, computed one way. **If we never do:** a prediction away from the stations has nothing to read, and each attempt computes the traits its own way.

Order: `planning/backlog.md`, move 32. Run `/planning-init <this issue>`: one phase, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 32, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 37: catchment traits per segment

**Why here:** the station recipe of the whole-station baseline (`scripts/temp_baseline_traits.R`) run once over every segment of the main-flow tree, with the prediction point, checked at every station of the holdout frame and published as wet's per-segment products are. It reads the province run's upstream means, so it runs where the full province run is, on move 28's run if that has merged and the shipped run otherwise; the traits it reads (elevation, position, snow, area, glacier and lake cover) are not zone layers, so it does not wait on move 28.

**Touches:** a new `scripts/segment_traits.R`, `inst/receipt/`, `research/temperature_network_model.md`, and the reader, the catalog and loader changes and the check report a new published tree needs (named at the plan gate)

**Decided at the gate:** stored data, the owner's: the dataset's ID, keys and schema, with crate's open rename of its source family in view; the point a prediction is made at (the segment's downstream end or its midpoint); whether the station recipe in `scripts/temp_baseline_traits.R` is called as it stands or made a shared function, which would clash with move 31.

| issue | title |
|---|---|
| #249 | Catchment traits and a prediction point for every stream segment |
