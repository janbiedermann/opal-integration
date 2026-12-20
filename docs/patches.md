# Patch series

Folders under `patches/` are topical; patch files carry a 4-digit global order in their name:

    patches/<folder>/NNNN-<name>.patch              single patch
    patches/<folder>/NNNN--<k>-of-<m>--<name>.patch part k of m of one oversized patch

The leading `NNNN` determines the apply order across all folders.

## Folders under `patches/`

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
