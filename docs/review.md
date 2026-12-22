# Reviewing the patch series

[Open patch review](https://janbiedermann.github.io/opal-integration/).

The browser reads a snapshot of the tracked `.patch` and `.patch.sh` entries
at the `master` revision linked below the patch list. Type `/` for search.
Combine words from IDs, subjects, patch paths and changed paths, or select a PR
group or nested topic. Previous and next patch follow the filtered series in
[patch ID order](patches.md). FOLLOWUP has its own list, outside the replay.

The initial example is 0005. Pick a file in the toolbar and use the arrows
to step through hunks. Click the file link or a hunk heading to share its
location (`#005703/3/2` means file 3, hunk 2). Links follow the current
series; use **Source** for the exact snapshot. Unified and split views show
the same content. Word highlighting pairs similar lines; very large rewrites
use positional pairing. Long lines may omit highlighting. Syntax is inferred
per line. Binary payloads are identified without decoding. Script entries
show Bash source only; building and viewing the site never executes them.

## Review comments

Choose **Patch** or **Directory** beside Source. The directory selector includes
parent groups, nested topics and FOLLOWUP. Each count covers that exact target.
The header speech bubble opens **Current** across both series; **Outdated**
keeps the original discussions accessible. Its count is included in the header.

Enter a public name and plain text, then preview and inspect the Bash command.
Drafts stay in this tab until reload. Run the command locally at the displayed
revision in a clean checkout. It creates and commits one JSON file, without
pushing. Follow the shared verification and push workflow. **Comments become
public in Git and on Pages.** Never include secrets or private discussion.
After publication, refresh the snapshot to see the comment.

A patch comment follows the exact ID **and** Git blob across directory moves.
Even message-only changes produce a different blob. A missing ID, changed
content or reused ID sends the comment to Outdated. Matching blobs under other
IDs are linked as candidates only. A directory is identified by its full path
and exists while it contains at least one patch, including descendants. A
renamed or removed directory leaves an outdated thread; recreating the same
path makes it current again. Check the original revision before starting a
new thread. No automatic transfer or deletion occurs.

### Direct authoring by agents and humans

Add one UTF-8 JSON object per comment at `metadata/comments/<uuid>.json`
(regular file, ASCII letters, digits, hyphens or underscores in the stem).
Use a unique filename, stage and commit just that file. Use a JSON serializer
for all fields. Required keys:

- `revision`: full 40-character lowercase `git rev-parse HEAD` of the reviewed
  snapshot; `created`: UTC timestamp from `new Date().toISOString()` with
  milliseconds; `author`: single-line public name (1–100 characters);
  `body`: plain text (1–8,000 characters). Names are self-reported. Check
  Git history for commit attribution.
- `target` for a patch: `{"kind":"patch","id":…,"path":…,"subject":…,"blob":…}`.
  Copy the four values from the reviewed build's `series.json` entry. Preserve
  leading zeros in the string ID. `path` is relative to the repository root;
  `blob` is `git rev-parse "HEAD:$path"`.
- `target` for a directory: `{"kind":"directory","path":"patches/corelib"}`.
  Use the complete path without a trailing slash.

Run the local build after committing. It validates tracked records and reports
the filename of malformed data. Inspect the target and counts before pushing.

## Proposing a move

Check one or more entries in the list and choose **Move**. With no boxes
checked, this selects the open patch. Choose an existing topic or enter a
new path relative to the displayed root, such as `corelib/string`. Use ASCII
letters, digits, underscores, dots and hyphens; start components with a letter,
digit or underscore. Keep active and FOLLOWUP selections separate.

Inspect the paths and Bash before copying. Run it in a clean local
`opal-integration` checkout at the exact displayed commit. It checks the
revision, working tree, tracked sources and destinations before moving files,
keeps filenames (including IDs) unchanged, and commits only those paths.
It never pushes. A stale revision means you should refresh the snapshot and
reselect. If a local hook or filesystem error interrupts a move, inspect
`git status` before proceeding. Check relative references in script patches,
then verify the full series as described in the [README](../README.md).

## Local preview

With Node.js 24, npm and Git installed, from the repository root:

```sh
cd _review
npm ci --ignore-scripts
npm test
npm run build
python3 -m http.server 8000 --bind 127.0.0.1 --directory dist
```

Open `http://127.0.0.1:8000/`. The build reads Git objects at `HEAD`, so
uncommitted patch edits are excluded. Only the frontend, local dependencies
and generated JSON are needed for hosting. Use an empty output directory
for publication. Assets and data URLs are relative to the site root.

## Publishing

With the Pages source set to **GitHub Actions**, pushes to `master` run
[Publish patch review](../.github/workflows/review.yml). To republish, use
**Actions → Publish patch review → Run workflow** on `master`. The workflow
requires public visibility, runs the tests, builds the full snapshot and
uploads only `_review/dist`. A separate job deploys that artifact with
Pages and OIDC permissions. No generated assets are committed.
