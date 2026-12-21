# Platform merge reconstruction

The former patch 0057 represented the first-parent diff of merge
`cf05a10588bfbc654c2e27e92819d67e00452f6b`. The patches below replace
that diff with a linear reconstruction; they apply at the same point and
produce the same merge-result tree `efad480ac7a51f6159049a92a4819d75fedc7a9b`.
The complete series still produces the tree in the README.

Original author and dates are retained for adapted source commits. They are
not verbatim cherry-picks: conflicts were resolved against the staging parent.
The first platform commit remains broad and these patches are not all
independently reviewed or known to pass tests. The Process priority patch
includes a larger Node driver conflict resolution, not solely the original
priority change. Patch 0057225 includes the string conflict resolution from
the platform merge as well as the original string optimization. Patches
attributed to hmdne are reconstruction changes, not original commits.
Patch 0057015 also incorporates the later removal of the SignalException
rescue and SystemExit filters. Patch 0057055 preserves a Time filter restored
by the merge.
Patches 005701515–005701595 separate the platform-specific filter changes
from 0057015 by target runtime; they retain the adapted changes from original
platform part 2 `f5373f5ab9c0b21b35e2ccc0cce891fcd8ab9e9e`.
Patches 005701501–005701509 likewise separate individual platform drivers,
headless runner and dependencies, and the original osascript removal.
Patch 0057335065 combines the loaded-feature API change from snapshot
`1610509042d7efff6ea84a21f16ec308d925bb25` with its JS builder and spec
adaptations from original merge follow-up
`b16cf5ed53e61bbf79858b3ed3a3b3ee329eaec1`, avoiding an incompatible
intermediate API.
Patch 0057335185 reproduces the REPL diff from original commit
`1610509042d7efff6ea84a21f16ec308d925bb25`; it is extracted from that
commit, rather than a separately recovered historical commit.
Patches 0057335175 and 0057335195 likewise reproduce that commit's exact
class allocation and inline-JavaScript benchmark diffs, respectively.
Patch 00573351955 reproduces its exact string coercion benchmark diff.
Patch 0057335085 reproduces the virtual-filesystem removal from the diff
between snapshots `82cc024d3a695be00b1c1c9789d38614f943fae6` and
`1610509042d7efff6ea84a21f16ec308d925bb25`; the filesystem is present in
the earlier snapshot. Patch 0057335105 includes the later snapshot's
write-only `IO.popen` filter with the subprocess changes.
Patches 0057335145 and 0057335165 extract, respectively, the temporary
`Kernel#__dir__` removal and string encoding-assignment change from that
same snapshot difference; neither is a recovered standalone commit.
Patches 0057125 and 0057145 incorporate the later snapshot's cosmetic
changes to the process-status comments and `break` syntax, respectively.
Patch 0057015 includes the merge's `opal/corelib/error.rb` resolution,
including the additional SystemExit definition retained at that boundary.
Patches 0057335–0057335225 split the later snapshot adaptation into topical
reconstruction patches, including the merge's runtime class and constant
resolution. Patch 005733475 extracts the coercion-helper definitions and
runtime helper call sites corresponding to original commit
`f35af25ac9176b645e533ed98deedfa274f26e31`; patches 005733485 and
005733495 extract additional core and standard library call sites.
Patches 0057045 and 0057075 likewise preserve the merge's language filters.
Patch 0057075 also omits a QuickJS runner that the merge removed, despite
the original commit subject mentioning its reintroduction; it also leaves
`test/nodejs/test_dir.rb` in place, as restored by the merge.
Its original RuboCop exclusions are restored, adapted to the staging parent's
existing runtime-wide exclusion; later exclusions are in patch 0057335205.
Patches 00570945 and 0057095 capture the removal of Bun and Deno support
and related filters from the historical baseline. Patches 00570955,
005709575 and 005709585 isolate FreeBSD recognition, obsolete lint exclusions,
and runner formatter removals from the same reconstruction.
Patch 005700245 extracts the vendored picomatch deletion present in the
first-parent diff of merge `cf05a10588bfbc654c2e27e92819d67e00452f6b`;
original follow-up `b16cf5ed53e61bbf79858b3ed3a3b3ee329eaec1` restores it.
Patch 005700255 extracts the legacy platform-driver deletions from original
commit `72bed9d48c46ac639b52efb236510070e4002ef8`; the same follow-up restores
those drivers.
Patch 005700065 extracts the strict MSpec expectation methods and their
activation from original commit `72bed9d48c46ac639b52efb236510070e4002ef8`.
Patch 005700085 extracts that commit's osascript platform filters.
Patch 005700095 extracts whitespace-only changes to spec filters from the same
original commit.
Patch 005700235 extracts its Etc library and related filters.
Patch 005700265 extracts runtime platform detection, Node-compatible driver,
and their runtime loading from the same original commit.
Patch 005700025 extracts the console, nonblocking and wait IO extensions
from the same original commit, after the shared IO foundation.
Patches 005700035 and 005700045 extract binding string conversion and numeric
infinity detection from that commit.
Patch 0057001 incorporates the merge's additions to `docs/encoding.md`.
Patch 0057 omits three uppercase-named encoding tables that were previously introduced
by the reconstruction and then removed by patch 0057335155. Neither the base
nor snapshot `1610509042d7efff6ea84a21f16ec308d925bb25` contains those paths;
the existing lowercase-named encoding tables remain untouched.
The osascript automation adapters and Cocoa application example from original
commit `72bed9d48c46ac639b52efb236510070e4002ef8` follow separately as
patches 00570025 and 0057005.
Patch 00570015 extracts that commit's Kernel formatting implementation and
its associated sprintf and printf spec-filter changes.
Patch 005700175 extracts its StringIO implementation and spec filters.
Patch 005700185 extracts its IO::Buffer move, implementation and test change.
Patch 0057001 extracts string and encoding changes and their related filters.
Patch 005700075 extracts the Edge runner from the same original commit.
Patches 0057, 0057015 and 0057055 preserve the original platform compatibility
entry points rather than replacing them and then restoring them at the merge.

These snapshot-derived patches cover differences without a recovered
commit-by-commit correspondence: the change to baseline
`82cc024d3a695be00b1c1c9789d38614f943fae6`, and
the changes between `00f1bb9e3da528da86bfa342f8e14ea26756d9e5` and
`1610509042d7efff6ea84a21f16ec308d925bb25`. Intermediate trees must
not be assumed equivalent to original history or independently functional.

For the topical patches 0057335–0057335225, nonblank changed lines were
compared by path with the difference between original snapshots
`82cc024d3a695be00b1c1c9789d38614f943fae6` and
`1610509042d7efff6ea84a21f16ec308d925bb25`. The changed lines match,
except for these identified adaptations:

- The regexp changes in 0057335125 and 0057335135 use
  `opal/opal/regexp_transpiler.rb` in staging rather than the original
  `lib/opal/regexp_transpiler.rb`; the changed lines match at the original path.
- In 0057335105, removed subprocess lines occur in original commits
  `be72823dd388357f884dba6cd2742772c9124fe0` and
  `b70ef21d6bd1ee6017ef8ed5a3d6344ed7779bfa`; the removed Windows filters
  are also present in original platform commits. Added lines occur in the
  later snapshot.
- In 00573352255, the removed `opts.each do |k,v|` occurs in
  `b70ef21d6bd1ee6017ef8ed5a3d6344ed7779bfa`; the spaced version occurs in
  the later snapshot.

This line-level check does not establish original commit boundaries, independent
correctness, or the absence of reconstruction artifacts elsewhere.

## Patch provenance

| Patch ID | Original source commit or reconstruction |
| --- | --- |
| `0057` | `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `005700001`–`005700007` | Directory, file, IO, process, spec harness, kernel and platform entrypoint changes extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `005700025` | IO extensions extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `005700035`, `005700045` | Binding and numeric changes extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `005700075` | Edge runner extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `0057001` | String and encoding changes extracted from `72bed9d48c46ac639b52efb236510070e4002ef8`, with merge documentation |
| `00570015` | Kernel formatting and filters extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `005700175` | StringIO implementation and filters extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `005700185` | IO::Buffer move and test extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `00570025` | osascript automation adapters extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `0057005` | Cocoa application example extracted from `72bed9d48c46ac639b52efb236510070e4002ef8` |
| `0057015` | `f5373f5ab9c0b21b35e2ccc0cce891fcd8ab9e9e` |
| `0057015001`–`0057015005` | File, IO, process, compatibility and spec harness changes extracted from `f5373f5ab9c0b21b35e2ccc0cce891fcd8ab9e9e` |
| `0057025` | `c19872f1b22baf359d2c3f492173f0b602309b5c` |
| `0057035` | `a21ef591ecd75b4c1fb0e837bcab8ea2865f6961` |
| `0057045` | `a08e5ab1863607553bbe213e5b22bbe0d2167315` |
| `0057055` | `b36cbe6629e638a452c130bbe2061d85c40709f2` |
| `0057065` | `29c27e6e629320519f0945a73b1915dee619a425` |
| `0057075` | `d363593c9b5b261b4d35e626046ed1a0a60917b7` |
| `0057085` | `db1e5e094f4bd7fc27c21957f2a2909c9d9cfe62` |
| `00570945` | Bun and Deno filter removals from baseline `82cc024d3a695be00b1c1c9789d38614f943fae6` |
| `0057095` | Bun and Deno support removal from baseline `82cc024d3a695be00b1c1c9789d38614f943fae6` |
| `00570955` | FreeBSD platform recognition from the same baseline |
| `005709575` | Obsolete lint exclusions removed in the same baseline |
| `005709585` | Runner formatters removed in the same baseline |
| `0057105` | `a9b57145d9fa55279a3e4dc05b77783d0008519b` |
| `0057115` | `95c030272df5794258fe7019da6de7a3c123ab3a` |
| `0057125` | `37f839af9fe0ecbce61c20baf3aed481467e638f` |
| `0057135` | `5234d76f9dce921c689e7e7113703a0903b651c4` |
| `0057145` | `be72823dd388357f884dba6cd2742772c9124fe0` |
| `0057155` | `b70ef21d6bd1ee6017ef8ed5a3d6344ed7779bfa` |
| `0057165` | `9e4e0e52c62afce2e78e115412019d76c0175ad0` |
| `0057175` | `00f1bb9e3da528da86bfa342f8e14ea26756d9e5` |
| `0057185` | `53ccaf66464cb4818488f4c6915c0bfaf8f960da` |
| `0057195` | `61b4a47e82b688258d626a8313b72363c1494b1c` |
| `0057205` | `a8f635ceddd8a68389dc08f68cec98ed59be6043` |
| `0057215` | `7de760f8dedaba960dc9830ab99e4dde895aeb7d` |
| `0057225` | `1d83e163e532be8dfca502c686463c095376b5cd` |
| `0057235` | `dcd0d6ec33e3b1217355021c6a61a5fa21d492fe` |
| `0057245` | `0b2305dc0304d62af74a39c32aa8668fe42b2cd7` |
| `0057255` | `fec9ee3f6aab417eb2204e33d76b2d5c4417c35c` |
| `0057265` | `93d346aa53a32a07b172a19db322f8e0e124640b` |
| `0057275` | `39215757b534ed1c3443ac305a59f1e19dbd1a6c` |
| `0057285` | `76648140cb3ff14b0b58312dc030999a402857c5` |
| `0057295` | `b11dff8e1fcb241a462f763c145b5ae8a5b93f74` |
| `0057305` | `879c74e8c2e6b03c55635f2e5cd02c820ecbd438` |
| `0057315` | `4b077d5602b892bbd0b02f35ed9a1652bdbf8a86` |
| `0057325` | `eea347705bcd871581a272eaa4ad8fbe26aac05e` |
| `00573345` | String and encoding documentation extracted from snapshot `1610509042d7efff6ea84a21f16ec308d925bb25` |
| `005733475` | Coercion-helper definitions and runtime helper call sites adapted from `f35af25ac9176b645e533ed98deedfa274f26e31` |
| `005733485` | Core and standard library coercion call sites adapted from `f35af25ac9176b645e533ed98deedfa274f26e31` |
| `005733495` | Further coercion call sites adapted from `f35af25ac9176b645e533ed98deedfa274f26e31` |
| `005733497` | Console and IO wait changes extracted from snapshot `1610509042d7efff6ea84a21f16ec308d925bb25` |
| `0057335125`, `0057335135` | Regexp transpiler changes between `82cc024d3a695be00b1c1c9789d38614f943fae6` and `1610509042d7efff6ea84a21f16ec308d925bb25`, at `lib/opal/regexp_transpiler.rb` in the original snapshots |
| `0057335`–`0057335225` | Topical reconstructions from the later snapshot adaptation; each patch identifies its subject |
| `00573352255`, `005733522575` | Spawn formatting and string comment separated from 0057335225; original sources above |
