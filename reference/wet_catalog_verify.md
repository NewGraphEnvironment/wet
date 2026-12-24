# Check published files against their manifest

`wet_catalog_verify()` says, file by file, whether what is at each
part's address is what the manifest lists. `wet_catalog_digest()` gives
one md5 that names the parts and their contents together, to record
which build a result was read from.

## Usage

``` r
wet_catalog_verify(catalog)

wet_catalog_digest(catalog)
```

## Arguments

- catalog:

  The parts, from
  [`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md),
  or some of its rows.

## Value

`wet_catalog_verify()`: `data.frame(key, ok, reason)`, one row per row
of `catalog`, in its order. `ok` is `TRUE` where the file matches, and
`reason` is then `""`. Otherwise `reason` is, for a URL,
`"unreachable: ..."` (no answer, with the error), `"HTTP <status>"` (any
status but 200), `"size differs"` or `"etag ... is not the md5"`; for a
local path, `"missing"`, `"size differs"` or `"md5 differs"`. A failure
to reach a file is a row that is not `ok`, never an error.

`wet_catalog_digest()`: one md5, 32 hexadecimal characters.

## Details

Files are overwritten in place when a tree is rebuilt. A reader that
must not mix two builds verifies the parts it reads before and after the
read, and records the digest.

## What is checked

For an `href` that is a URL, an anonymous HEAD request: the file's size,
and its ETag against the manifest's md5. Nothing is downloaded. An ETag
is a file's md5 only where the file was uploaded in one part, as wet's
are; a copy uploaded in several parts reads as not matching. For a local
path, the file's own size and md5.

Only the rows given are checked, so a subset of a catalogue verifies
those parts alone. Neither function covers the build's receipt or the
fit published beside the discharge parts, which are attributes of the
catalogue and not rows of it.

## The digest

The md5 of the lines `<key> <md5>`, one per row, sorted bytewise and
each ending in a newline. It is made from the manifest and reads no
file, so it says what the manifest lists; `wet_catalog_verify()` says
whether the files agree. The digest of a subset names that subset.

## See also

[`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md),
and
[`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md),
which checks each part it loads.

## Examples

``` r
# a tiny made-up tree laid out as the published one, in a temporary directory
cat <- wet_catalog(wet:::wet_traits_example())
#> duckdb keeps downloaded extensions and secrets in a temporary directory:
#> ℹ /tmp/RtmpHF5GH0/duckdb
#> This is removed when the R session ends.
#> • Extensions are re-downloaded each session.
#> • Secrets are lost.
#> ℹ Run duckdb(shared_home = TRUE) (or create ~/.duckdb) to keep them (suitable for most users).
#> ℹ Run duckdb(shared_home = FALSE) to accept the temporary directory (and silence this message).
#> ℹ See ?duckdb_storage for details and alternatives.
#> duckdb keeps downloaded extensions and secrets in a temporary directory:
#> ℹ /tmp/RtmpHF5GH0/duckdb
#> This is removed when the R session ends.
#> • Extensions are re-downloaded each session.
#> • Secrets are lost.
#> ℹ Run duckdb(shared_home = TRUE) (or create ~/.duckdb) to keep them (suitable for most users).
#> ℹ Run duckdb(shared_home = FALSE) to accept the temporary directory (and silence this message).
#> ℹ See ?duckdb_storage for details and alternatives.
wet_catalog_verify(cat)[c("ok", "reason")]
#>     ok reason
#> 1 TRUE       
#> 2 TRUE       
wet_catalog_digest(cat)
#> [1] "034652922b18ef62b55f45dc5229fb4e"
# a file that is no longer what the manifest lists
write("changed", cat$href[1])
wet_catalog_verify(cat)[c("ok", "reason")]
#>      ok       reason
#> 1 FALSE size differs
#> 2  TRUE             
if (FALSE) { # \dontrun{
# the published traits of one watershed group, checked before they are read
traits <- wet_catalog(tree = "catchment")
wet_catalog_verify(traits[traits$code == "BULK", ])
} # }
```
