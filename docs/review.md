# Reviewing the patch series

[Open patch review](https://janbiedermann.github.io/opal-integration/).

The browser reads a snapshot of the tracked `.patch` and `.patch.sh` entries
at the `master` revision linked below the patch list. Type `/` for search.
Combine words from IDs, subjects, patch paths and changed paths, or select a PR
group or nested topic. **Previous patch** (`[`) and **Next patch** (`]`) follow
the filtered list in [patch ID order](patches.md). When the open patch is
outside the filter, they follow its full series. FOLLOWUP has its own list,
outside the replay.

The initial example is 0404. Scroll through all files in one view, or open
the file count to search and jump. The arrow buttons step through hunks.
Click the file link or a hunk heading to share its
location (`#005703/3/2` means file 3, hunk 2). Links follow the current
series; use **Source** for the exact snapshot. Unified and split views show
the same content. Word highlighting pairs similar lines; very large rewrites
use positional pairing. Long lines may omit highlighting. Syntax is inferred
per line. Binary payloads are identified without decoding. Script entries
show Bash source only; building and viewing the site never executes them.

Choose **Show … unchanged lines** to expand the omitted source before,
between or after hunks. The build starts from the pinned Opal base, reads
checksum-verified public vendor inputs, and reconstructs text changes in
series order. FOLLOWUP changes are each compared with the completed series.
The build checks old lines and handles uniquely matching offsets in edited
patches. Hover a corrected hunk heading to see the original range.
If source cannot be established, the file has an explicit unavailable
notice. Check **Source** for exact bytes of non-UTF-8 fixtures. See
[inputs](../_review/sources.py) and [reconstruction](../_review/context.js)
when updating vendor scripts: new script effects may require a data import.

## Review comments

Click a line to open a comment editor immediately below it. On unchanged lines
in unified view, click the old or new line number to choose the side; the
code defaults to new. Line links such as `#0404/1/old-72` and `#0404/1/new-74`
identify the file position and side. Published threads appear inline, including
inside automatically expanded context. Click the line again to add a reply.

Choose **Patch** or **Directory** beside Source for wider discussion. Patch
counts include line comments. The searchable directory tree includes parent
groups, nested topics and FOLLOWUP. Up/down moves between choices, left/right
collapses or expands, and Enter selects. Directory badges count comments
directly on that path, excluding descendants, patch comments and Outdated.
The header speech bubble opens **Current** across both series; **Outdated**
keeps the original discussions accessible. Its count is included in the header.

Enter a public name and plain text, then preview and inspect the Bash command.
Drafts stay in this tab until reload. Run the command in your local
`opal-integration` checkout, even on a different history. The reviewed
revision and target are recorded verbatim; neither needs to exist locally.
The command commits only the new JSON file, leaving other staged and unstaged
work alone. Finish any conflict, merge, cherry-pick or rebase first. It never
pushes. Follow the shared verification and push workflow. **Comments become
public in Git and on Pages.** Never include secrets or private discussion.
After publication, refresh the snapshot to see the comment.

A patch comment follows the exact ID **and** Git blob across directory moves.
Even message-only changes produce a different blob. A missing ID, changed
content or reused ID sends the comment to Outdated. A line comment additionally
requires the file position, path, side, line number and exact line text to
match; changed or unavailable context goes to Outdated. Matching blobs under other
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
  `blob` is the Git blob ID of the patch at the reviewed revision.
- `target` for a line: the same fields with `kind` set to `line`, plus `file`
  (displayed path), `index` (zero-based file position), `side` (`old` or `new`,
  always `new` for scripts), `number` (one-based line number on that side)
  and `context` (the exact line including whitespace, without diff prefix or LF).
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
`opal-integration` checkout. It checks the working tree, tracked source paths,
their displayed blob IDs and destinations before moving files,
keeps filenames (including IDs) unchanged, and commits only those paths.
It never pushes. Unrelated commits are fine. Refresh and reselect if the
patches changed or moved. If a local hook or filesystem error interrupts a move, inspect
`git status` before proceeding. Check relative references in script patches,
then verify the full series as described in the [README](../README.md).

## Local preview

With Node.js 24, npm, Git, Python 3 and curl installed, from the repository root:

```sh
cd _review
npm ci --ignore-scripts
npm test
npm run build
python3 -m http.server 8000 --bind 127.0.0.1 --directory dist
```

Open `http://127.0.0.1:8000/`. The build reads Git objects at `HEAD`, so
uncommitted patch edits are excluded. The first build needs network access
for source archives cached under `tmp/downloads/`. Only the frontend, local dependencies
and generated JSON are needed for hosting. Use an empty output directory
for publication. Assets and data URLs are relative to the site root.

## Publishing

With the Pages source set to **GitHub Actions**, pushes to `master` run
[Publish patch review](../.github/workflows/review.yml). To republish, use
**Actions → Publish patch review → Run workflow** on `master`. The workflow
requires public visibility, runs the tests, builds the full snapshot and
uploads only `_review/dist`. A separate job deploys that artifact with
Pages and OIDC permissions. No generated assets are committed.
