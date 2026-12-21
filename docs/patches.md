# Patch series

The active series under `patches/` adapts the original first-parent commits
mostly in chronological order, with dependency-driven moves and a topically split platform merge; see
[original history](../metadata/original-history.md). Group patches by
subsystem and prospective PR, keeping implementation and associated specs
and filters together. A directory is a review candidate, not a claim that
its contents are independently applicable or ready to submit.
Cross-subsystem patches remain grouped by their primary purpose; classification
does not imply that they are independent.

## Patch IDs

Each patch has a globally unique ID of four or more digits:

    patches/<subsystem>/<feature>/<id>-<name>.patch      single patch
    patches/<subsystem>/<feature>/<id>-<name>.patch.sh   script patch

An ID must not be reused by any other numbered file under `patches/`,
including auxiliary files and sidecars, regardless of directory or extension.
Changes to the applied tree must be numbered `.patch` or `.patch.sh` entries,
not unnumbered `.diff` sidecars manually applied by scripts. Preserve existing
active patch IDs and execution order when resolving collisions.

## Follow-up patches

`patches/FOLLOWUP/` contains separately applied changes, not part of the
normal reconstructed history. The normal runner excludes the entire subtree,
including its auxiliary inputs; its numbered files still reserve unique IDs.
To apply a normal follow-up patch, first replay the active series and verify
the tree in the root README, then run in that Opal checkout:

    git am /absolute/path/to/opal-integration/patches/FOLLOWUP/0872-fix-chrome-cdp-dependency-lookup.patch

The resulting tree differs intentionally from the documented reconstructed
tree. Apply follow-ups only when their prerequisites and desired behavior are
appropriate.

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

Successful results are cached under `tmp/patch_sh/` by the input Git tree,
script mtime and contents, active auxiliary files under `patches/`, and download
helper contents. If another external input changes the expected result, touch
the affected `.patch.sh` or remove its `.results` directory before replaying.
The vendoring scripts cache archives independently under `tmp/downloads/` by
their expected SHA-256; cached bytes are checked on every use. Failed or
incomplete downloads are never published. Remove that directory to force
downloads again.
Git patches preserve executable bits, not other filesystem permission bits.

Run `scripts/test-apply.sh` to check mixed series and failure handling.
