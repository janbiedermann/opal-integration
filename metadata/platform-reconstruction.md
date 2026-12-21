# Platform merge split

Patches 0057 through 005709 divide the adapted first-parent diff of original
merge `cf05a10588bfbc654c2e27e92819d67e00452f6b` into topical changes.
Each patch is part of that merge's diff, not a separately recovered historical
commit. Original attribution refers to the merge. The merge brought in
platform foundation changes from its second parent; its actual graph and
individual source commits remain available in the original repository.

The patches partition the merge diff by path, preserving its file contents,
file modes and deletions; related source and destination paths stay together
where Git detects a rename. At the end of the group, the tree matches original
merge `cf05a10588bfbc654c2e27e92819d67e00452f6b` except for `AGENTS.md`:
the consolidated guide was placed earlier in patch 0014 instead of restoring
and later replacing the branch's historical guide.
The filesystem group keeps shared File/IO foundations together and separates
FileUtils (00570425), Pathname (00570435), StringIO (00570445),
open-uri (00570455) and YAML loading (00570465); tests and filters follow
their corresponding library where they can be separated by path.
Path-level grouping may combine distinct changes within a file and leave
dependencies between patches. Intermediate commits have not been independently
verified to build or pass tests and should not be assumed bisectable.

The earlier reconstruction replayed divergent historical iterations and
snapshot adaptations as if they were a linear ancestor of the merge. This
introduced intermediate changes that the real merge did not contain. The
current split instead uses the original merge's adapted first-parent diff
directly. The original follow-up patches remain in their historical order;
they include restorations after the merge.
