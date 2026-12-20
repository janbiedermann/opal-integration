# Patch correspondence

[Original history](original-history.md) describes the active recovered
first-parent series and how to regenerate it.

[Review findings](review-findings.md) records reproduced issues and coverage
gaps found while evaluating individual patches.

`correspondence_to_the_original_patchset.json` maps each archived topical patch ID to
candidate commits in `janbiedermann/opal`'s `handle_rack` history. The history
was examined from base `abf15821c36dbc0fbc04ad53226deeb156c669d8` through
branch tip `952f69c29400186350dd3c50e158847833603982` on 2026-12-20.
The branch tip is not identical to the consolidated staging tree: it contains
additional or changed files.

This is an evidence index, **not an exhaustive or independently verified
account of authorship**. The staging series reconstructs a net tree and can
combine changes, discard intermediate changes or split individual files.
Matches based on surviving lines omit changes later overwritten or removed;
identical boilerplate can also produce misleading matches.

Each entry records the full original commit ID, an extent and its evidence:

- `partial`: the original commit's number of changed lines or paths exceeds
  the entire staging patch's, so the staging patch cannot represent its full
  diff verbatim. It does not claim that every line in the original survives.
- `unverified`: the exact extent, including whether it is partial, has not
  been established. In particular, path-only matches are candidates.
- `surviving_lines`: lines attributed by Git blame to both commits in a file
  whose final contents match in the staging and original trees.
- `identical_path_change`: the same path, mode, old blob and new blob were
  changed in both histories.
- `last_change_to_absent_paths`: the last first-parent change to a path absent
  from the original tip. This is path-level evidence, not proof of an
  identical deletion or move.
- `matching_added_lines`: distinct nontrivial added lines shared with a
  historical `AGENTS.md` change. This is weaker than a positional match.
- `path_correspondence`: a manually identified candidate for a split bundle.
- `recovered_original_code_and_spec`: the original code diff and an identical
  added spec were extracted together from the staging series. A `partial`
  entry omits other original paths, which the patch message identifies.
- `recovered_original_filter_lines`: historical filter additions recovered as
  prerequisites for an associated fix; other original changes are omitted.
- `recovered_original_path_diffs`: original path-level diffs recovered
  together, including associated specs and filters where present.
- `reassigned_original_path`: an original path-level change, or a portion of
  it, deliberately placed with a different feature patch.

The original branch has merges; path-level evidence uses first-parent changes.
Intermediate split content and changed final files are not fully traced.
The older candidate entries describe the topical series as indexed on 2026-12-20;
subsequent extractions can move contributions out of those patches.
Re-evaluate their evidence against the current series before using it.
