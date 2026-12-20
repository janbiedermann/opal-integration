# opal-integration

Historical `handle_rack` patches, followed by a staging-specific reconciliation
to the previously documented consolidated tree. First-parent changes are
preserved in order, even where subsequently revised; merge diffs are linearized.

- Base: `abf15821c36dbc0fbc04ad53226deeb156c669d8` (opal-js/opal master, 2026-05-01)
- Result: exactly the tree of consolidated commit `f229426cc`
  (`git write-tree` afterwards must print `29b5e14ba548fb5986089196ab6bc90c37646420`)

## Layout

- `patches/history/` contains the recovered first-parent series and the
  consolidated-tree reconciliation. See [original history](metadata/original-history.md).
- `archive/consolidated/patches/` retains the previous topical series and its
  patch IDs for existing review findings and correspondence.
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
directory. Only the script's modification time controls reuse. Touch the
script after changing its inputs, or remove `tmp/patch_sh/` to regenerate all.
On a cache miss, vendoring scripts download pinned upstream archives over HTTPS;
they require `curl`, `tar`, `sha256sum`, and network access. The archive
checksums are verified before extraction.
See [patch metadata](docs/patches.md#commit-metadata) for author and message defaults.
Each script separates batches of ordinary patches. `git am --continue`
and `git am --abort` affect only the current batch. If a batch fails,
later scripts and batches do not run automatically.

Afterwards, in the Opal checkout, run `git submodule update --init` to sync the new
`spec/ruby`/`spec/mspec` pointers (`test/cruby` is removed by the series),
then verify with `git write-tree` against the hash above.

To apply the archived topical series instead, use
`PATCHES_DIR="$PWD/archive/consolidated/patches" ./scripts/apply.sh /path/to/opal-checkout`.
The archived script-patch cache is shared with the default cache; remove or
refresh affected cache entries if script inputs have changed.
