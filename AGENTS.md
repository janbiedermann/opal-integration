# Shared staging workflow

Three collaborators work directly on `master`. Repeat this cycle for each change:

1. Make one atomic commit per independently reviewable change. Stage only your work.
2. Verify the change. For patch edits, apply the full series to a clean Opal
   checkout at the base in [README.md](README.md). If the resulting tree should
   be unchanged, compare `git write-tree` with the documented hash.
3. Fetch `origin/master` immediately before pushing. If it advanced, integrate
   the incoming commits, preserve collaborators' changes, and rerun affected checks.
4. Push the verified commit to `origin/master` immediately, before starting
   the next change. If the push is rejected because `master` advanced, repeat
   step 3 and retry. Never force-push.

When splitting or inserting patches, follow the [patch ID ordering rules](docs/patches.md)
to preserve existing IDs.
