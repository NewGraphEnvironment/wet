# The published files at their new address, and where a new HYDAT release comes from (#417)

## Outcome

wet's defaults now read the four published trees, and PCIC's per-year files, at `https://fresh-bc.data.a11s.one/`, where a download costs the publisher nothing up to 1 TB a month (#409). The files are the bucket's own, and every option still takes the bucket's address. The publish scripts stay on the bucket, so a check after an upload does not rest on the other address's settings; `wet_catalog_same()` is how the code says the two are one tree, and a test holds both. wet no longer downloads HYDAT (#405): a person does, on the owner's answer of 2027-01-02, and `wet_hydat()` says which file, from where, where to put it and the line that checks it in full. Nothing was published and no table was rebuilt. What was learned: the sentences around a change need the same check as the change. Six review rounds found no defect in the package's code or the publish scripts, and their findings were comments, test titles and notes that claimed more than the code ensures, and a test that did not see all its title said. What lasts is in `research/discharge_publish.md`, "Where".

## Measurement

- **The new address keeps no copy between requests:** its cache setting's shortest, default and longest times are all 0, and three reads in a row of one part of each tree were each passed to the bucket (2027-01-01 and 2027-01-02). So the default did not wait for an upload, and no part needs a cache header. No part was overwritten to try it.
- **The same files at both addresses:** 760, 323, 247 and 15 files matched their size and md5, and one read per reader returned identical values at both.
- **The article** differs, before and after, in one piece of text of 721 and one link of 181: the manifest's address.
- **The full check of a HYDAT file** takes 40 s on 1.3 GB, and the check on every call 0.2 s. The full check finds a broken page, not one changed value.
- **25 planted defects**, each in a copy of its own, each failing a test.
- **A wrong turn:** a new test was run against the old code without standing in for the download, and that code asked ECCC's site for its index and was refused (HTTP 403). No file was downloaded, and the code is gone.

## Owed

- The air, catchment and scenario trees are each built again before their next upload, since files in their code lists changed
- After move 53's upload, one part it overwrote is read at both addresses and the two ETags are equal: the policy says so, and this is the first overwrite that can show it

Closed by: the pull request for branch 417-backlog-move-57-the-published-files-at-t
