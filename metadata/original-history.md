# Original history

The original `janbiedermann/opal` `handle_rack` history examined here runs
from base `abf15821c36dbc0fbc04ad53226deeb156c669d8` through tip
`952f69c29400186350dd3c50e158847833603982`. The original tip's tree is
`207ee96d087d8516c97c256830563d9e55c91fd0`, not the consolidated staging
tree described in the repository README.

The active `patches/history/0001-*` through `0871-*` are the original
first-parent changes, including changes later reverted or overwritten. The
final `0872-consolidated-target.patch` reconciles the original tip to the
previously documented consolidated staging tree.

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
This reproduces the original tip tree. The first-parent series contains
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
through the two second parents rather than the first-parent chain. The two
first-parent merge diffs incorporate their changes. Consult the original graph
for those commits and merge ancestry.
