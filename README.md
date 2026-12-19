# opal-integration

Topical patch series carrying Opal's `master` tree to the consolidated
`handle_rack` state (32 squashed commits, ~3.6k changed paths), split so that
each patch is small enough to review with an LLM.

- Base: `abf15821c36dbc0fbc04ad53226deeb156c669d8` (opal-js/opal master, 2026-05-01)
- Result: exactly the tree of consolidated commit `f229426cc`
  (`git write-tree` afterwards must print `29b5e14ba548fb5986089196ab6bc90c37646420`)

## Layout

Folders are topical; patch files carry a 4-digit global order in their name:

    <folder>/NNNN-<name>.patch              single patch
    <folder>/NNNN--<k>-of-<m>--<name>.patch part k of m of one oversized patch

The leading `NNNN` determines the apply order across all folders.

## Applying

From an Opal checkout sitting at the base commit:

    ./apply.sh /path/to/opal-checkout

Patches apply with `git apply --index` (submodule pointer changes need the
index mode). Afterwards run `git submodule update --init` to sync the new
`spec/ruby`/`spec/mspec` pointers (`test/cruby` is removed by the series),
then verify with `git write-tree` against the hash above.

## Folders

- `tooling/` - Node.js task runner, test harness, CI workflow
- `parser/` - JS port of Prism + its fixtures/specs/benchmarks
- `compiler/` - JS compiler, builder, CLI
- `runtime/` - opal/runtime JS runtime and entry points
- `corelib/` - Ruby core classes (IO/File/Dir first, then the rest)
- `payload/` - vendored JS dependencies (terser, chrome-remote-interface,
  ws, source-map, acorn, js-yaml, minitest) incl. the move from
  `lib/opal/cli_runners/node_modules` to `lib/opal/dependencies`
- `drill/` - the running CLI with node/browser runners
- `up/` - rack server command and examples
- `gems/` - RubyGems port, Bundler port, their specs
- `irb/` - IRB port, Reline driver, Prism Ruby API
- `stdlib/` - standard library (bigdecimal/fileutils, stringio/pathname,
  digest/base64, uri, net/http, date, yaml, zlib)
- `coverage/` - line-coverage instrumentation and the Coverage library
- `lsp/` - JavaScript language server
- `vscode/` - VS Code extension + adapter
- `bench/` - benchmark suite
- `specs/` - mspec harness (selection + filters) and minitest suites
- `cleanup/` - removal of the Ruby toolchain, bin/ wrappers, Ruby-era config
- `meta/` - README/HACKING/CONTRIBUTING, dotfiles, npm config, submodule bumps
- `docs/` - user documentation, AGENTS.md

## Notes

- Diffs use rename detection, so moved files (notably the vendored
  dependencies) appear as renames and stay small.
- A few very large files are split into content-prefix chains
  (`k-of-m` parts); intermediate stages of a single file may be
  syntactically incomplete - the final result is byte-identical.
- Minified single-line bundles (e.g. `terser/dist/bundle.min.js`, source
  maps) cannot be split mechanically and stay one patch each.
