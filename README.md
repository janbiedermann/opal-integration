# opal-integration

Topical patch series carrying Opal's `master` tree to the consolidated
`handle_rack` state (32 squashed commits, ~3.6k changed paths), split so that
each patch is small enough to review with an LLM.

- Base: `abf15821c36dbc0fbc04ad53226deeb156c669d8` (opal-js/opal master, 2026-05-01)
- Result: exactly the tree of consolidated commit `f229426cc`
  (`git write-tree` afterwards must print `29b5e14ba548fb5986089196ab6bc90c37646420`)

## Layout

- `patches/` contains the [topical patch series](docs/patches.md).
- `scripts/` contains tools for working with the series.
- `docs/` contains documentation for this integration repository.

## Applying

From this repository's root, point the script at a clean Opal checkout
at the base commit:

    ./scripts/apply.sh /path/to/opal-checkout

Patches apply with `git apply --index` (submodule pointer changes need the
index mode). Afterwards, in the Opal checkout, run `git submodule update --init` to sync the new
`spec/ruby`/`spec/mspec` pointers (`test/cruby` is removed by the series),
then verify with `git write-tree` against the hash above.
