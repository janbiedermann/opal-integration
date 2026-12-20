# Patch series

The active `patches/history/` series recovers the original first-parent
commits in chronological order; see [original history](../metadata/original-history.md).
The following conventions describe the archived topical series under
`archive/consolidated/patches/`; its IDs remain useful for existing reviews.

Each patch has a globally unique ID
of four or more digits:

    patches/<folder>/<id>-<name>.patch              single patch
    patches/<folder>/<id>-<name>.patch.sh           script patch
    patches/<folder>/<id>--<k>-of-<m>--<name>.patch part k of m of one oversized patch

Sort IDs as text in byte order (`LC_ALL=C`), across all folders. A shorter
ID comes before its extensions: `0001`, `00012`, `00015`, `0002`.

When splitting `0001`, keep `0001` for the first part and append digits
for the rest. Leave gaps: `000125` fits between `00012` and `00015`.
Avoid ending an added suffix in `0`: nothing fits between `0001` and
`00010`. To insert before `00011`, use `000105`. Leave other IDs intact.

## Commit metadata

Each patch becomes one commit. Missing fields default independently:

- Author: `unknown <unkn@wn.local>`
- Subject: the filename including `.patch` or `.patch.sh`, without the directory
- Author date: application time

To supply metadata, replace the introductory comments with mail headers
followed by a blank line. The optional message body goes before the diff:

```text
From: Example Author <author@example.org>
Date: Tue, 1 Dec 2026 10:00:00 +0000
Subject: tooling: add Node.js tasks

Explain the change here.

diff --git a/example b/example
```

`Author:` also works in place of `From:`. A single `git format-patch`
message per file works directly. The committer is the person running
the script, regardless of the patch author.

## Script patches

The runner invokes `bash /path/to/<id>-<name>.patch.sh` from the root of
the clean target checkout after committing all earlier patches. Write changes
there and print [commit metadata](#commit-metadata) to stdout. Send progress
to stderr. For example:

```bash
#!/usr/bin/env bash
set -euo pipefail
echo 'Generating the file list' >&2
git ls-files src/ > sources.txt
echo 'Author: Example Author <author@example.org>'
echo 'Subject: build: list source files'
```

An empty stdout uses the defaults. The runner stages changes with `git add -A`
and creates one commit. Explicitly `git add -f` any ignored files you intend
to include. Keep temporary files outside the checkout and leave `HEAD` alone.
If the script exits nonzero, the runner stops before committing its changes
and leaves them available for inspection.

Successful results are cached under `tmp/patch_sh/` with the script's
modification time. An exact mtime match is the only reuse check. If a
supporting file or an earlier patch changes the expected result, touch the
affected `.patch.sh` or delete its cached `.patch` before replaying.
Git patches preserve executable bits, not other filesystem permission bits.

Run `scripts/test-apply.sh` to check mixed series and failure handling.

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

- The RubyGems port starts with selected files from upstream commit
  `fca2eb331a577c8061e257e9ba92fc120c0e9362`, followed by the local
  adaptation patch. The revision was chosen by comparing changed-line
  counts for the selected `lib/rubygems/` paths against 671 upstream
  revisions touching RubyGems since 2026-03-01; it tied for the smallest
  diff (6,296 added and deleted lines combined). Two Opal-only files have
  no counterpart at that revision and are added by the adaptation patch.
- Bundler uses the same upstream revision and imports only the files in
  `patches/gems/bundler-files.txt`, followed by its Opal adaptation patch.
- The js-yaml and ws scripts import their pinned upstream sources before
  applying the local modifications and generated js-yaml bundles. The
  source-map support bundles and minitest changes remain patches because
  they contain local adaptations, rather than unmodified package imports.

- Diffs use rename detection, so moved files (notably the vendored
  dependencies) appear as renames and stay small.
- A few very large files are split into content-prefix chains
  (`k-of-m` parts); intermediate stages of a single file may be
  syntactically incomplete - the final result is byte-identical.
- Minified single-line bundles (e.g. `terser/dist/bundle.min.js`, source
  maps) cannot be split mechanically and stay one patch each.
