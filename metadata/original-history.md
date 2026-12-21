# Original history

The original `janbiedermann/opal` `handle_rack` history examined here runs
from base `abf15821c36dbc0fbc04ad53226deeb156c669d8` through tip
`952f69c29400186350dd3c50e158847833603982`. The original tip's tree is
`207ee96d087d8516c97c256830563d9e55c91fd0`, not the consolidated staging
tree described in the repository README.

The active `patches/history/` series follows the original first-parent
changes in order, including changes later reverted or overwritten. The
platform merge at patch 0057 is an exception: its adapted first-parent diff
is split into topical patches rather than reproduced as one commit; see
[platform reconstruction](platform-reconstruction.md). Together with three
added vendoring scripts, the series produces the previously documented
consolidated tree:

- Historical changes to the 12 branch working-note files are preserved.
  Patch 08716 adapts their removal in the source consolidation tree
  `f229426cc04bff5fe88ab9a4907f47ebebfe3f5e` to the original branch tip.
- Historical `AGENTS.md` changes are kept with their original commits,
  including commits previously omitted because they changed only that file.
  Patch 08715 adapts the guidance rewrite in original consolidation commit
  `f229426cc04bff5fe88ab9a4907f47ebebfe3f5e` to the historical branch's
  guide; unlike the source commit, it also removes the intervening guide changes.
- Patch 0802 retains the original manifest test's changelog requirement.
  Patch 08716 includes its change in the source consolidation tree, where the
  changelog is absent. Entries still left without a diff were removed;
  numbering retains gaps to identify their original positions.
- Scripts 01825, 0408 and 04355 import pinned upstream dependencies immediately
  before their historical introduction; the following historical patches
  retain the corresponding local adaptations and other changes.

The filenames retain source commit IDs as provenance, not as claims that the
adapted patches or replayed commits are identical to the originals.

To regenerate the original first-parent changes, obtain the commits in an
Opal Git repository and run:

```sh
git -C /path/to/opal fetch https://github.com/janbiedermann/opal.git refs/heads/handle_rack
bash scripts/export-original-series.sh /path/to/opal /path/to/new-output-directory
```

The new directory contains `commits.txt` in chronological order and one
numbered, binary-capable mail patch per first-parent commit. Each filename
contains the full original commit ID. Apply the numbered patches in order
with `git am --keep-cr --whitespace=nowarn` to a clean checkout of the base.
This exported, unmodified series reproduces the original tip tree, not the
consolidated staging tree. The first-parent series contains
871 commits, including two merges represented by their complete first-parent
diffs. Their second-parent histories are not reconstructed as independent
commits in the linear replay; use the original Git history for the complete
merge graph, original commit IDs and committer metadata.

The recovered commits are not necessarily independently reviewable or
approved upstream. In particular, the original tip includes files and changes
not in the consolidated staging tree. The earlier topical series remains under
`archive/consolidated/patches/`.

The original tip's reachable graph has 915 commits after the base. First-parent
replay alone is not a full graph reconstruction: 44 commits are reachable
through the two second parents rather than the first-parent chain. The active
series splits one adapted merge diff by topic; consult the original graph for
full merge ancestry.
