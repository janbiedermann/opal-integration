# opal-integration

[Browse the patches](https://janbiedermann.github.io/opal-integration/) ·
[Review guide and local setup](docs/review.md)

Historical `handle_rack` patches, adapted to produce the previously
documented consolidated tree. The first-parent series retains later revisions;
the platform merge diff is split into topical patches.

- Base: `abf15821c36dbc0fbc04ad53226deeb156c669d8` (opal-js/opal master, 2026-05-01)
- Result: exactly the tree of consolidated commit `f229426cc`
  (`git write-tree` afterwards must print `29b5e14ba548fb5986089196ab6bc90c37646420`)

## Layout

- `patches/` contains the adapted first-parent series, organized by subsystem
  and feature. See [original history](metadata/original-history.md).
- `metadata/` documents the source commits and [platform merge split](metadata/platform-reconstruction.md).
- `scripts/` contains tools for working with the series.
- `docs/` contains documentation for this integration repository.

## Applying

From this repository's root, point the script at a clean Opal checkout
at the base commit:

    ./scripts/apply.sh /path/to/opal-checkout

The runner creates one commit per patch on the current Opal branch.
It applies `.patch` files with `git am` and executes
[`.patch.sh` scripts](docs/patches.md#script-patches) with Bash in the
target checkout. Configure a Git committer identity there first.
Script results are cached as patches in the gitignored `tmp/patch_sh/`
directory, keyed by the input tree, script mtime and contents, and auxiliary
active files under `patches/` (excluding `patches/FOLLOWUP/`). Touch the script after changing other inputs, or remove
`tmp/patch_sh/` to regenerate all. Vendoring scripts independently cache
checksum-verified archives in `tmp/downloads/`, so regeneration reuses them.
Uncached downloads require `curl` and network access; extraction requires
`tar` and `sha256sum`.
See [patch metadata](docs/patches.md#commit-metadata) for author and message defaults.
Each script separates batches of ordinary patches. `git am --continue`
and `git am --abort` affect only the current batch. If a batch fails,
later scripts and batches do not run automatically.

Afterwards, in the Opal checkout, run `git submodule update --init` to sync the new
`spec/ruby`/`spec/mspec` pointers (`test/cruby` is removed by the series),
then verify with `git write-tree` against the hash above.

Separately applicable changes in `patches/FOLLOWUP/` are excluded from this
replay; see [follow-up patches](docs/patches.md#follow-up-patches).
