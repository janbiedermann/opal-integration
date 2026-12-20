#!/usr/bin/env bash
# Exercise mixed series in an isolated repository.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"/{scripts,patches/a,patches/z}
cp "$(dirname "$0")/apply.sh" "$tmp/scripts/"
cd "$tmp"
git init -q target
export GIT_AUTHOR_NAME=Tester GIT_AUTHOR_EMAIL=test@example.org
export GIT_COMMITTER_NAME=Tester GIT_COMMITTER_EMAIL=test@example.org
git -C target commit -qm base --allow-empty
export CACHE_RUNS="$tmp/runs"

cat > patches/z/0001-start.patch <<'EOF'
diff --git a/input b/input
new file mode 100644
--- /dev/null
+++ b/input
@@ -0,0 +1 @@
+start
EOF
cat > patches/a/00012-generate.patch.sh <<'EOF'
set -eu
echo run >> "$CACHE_RUNS"
mv input output
echo generated >> output
echo 'generating output' >&2
echo 'Author: Builder <builder@example.org>'
echo 'Date: Tue, 1 Dec 2026 10:00:00 +0000'
echo 'Subject: build output'
echo
echo 'Generated from input.'
EOF
echo 'touch extra' > patches/z/00015-extra.patch.sh
cat > patches/a/0002-end.patch <<'EOF'
diff --git a/output b/output
--- a/output
+++ b/output
@@ -1,2 +1,3 @@
 start
 generated
+end
EOF
scripts/apply.sh target
git -C target log --reverse --format='%an <%ae> %s' HEAD~4..HEAD > actual
diff -u - actual <<'EOF'
unknown <unkn@wn.local> 0001-start.patch
Builder <builder@example.org> build output
unknown <unkn@wn.local> 00015-extra.patch.sh
unknown <unkn@wn.local> 0002-end.patch
EOF
[[ $(git -C target show -s --format=%ai HEAD~2) == '2026-12-01 10:00:00 +0000' ]]
[[ $(git -C target show -s --format=%b HEAD~2) == 'Generated from input.' ]]
[[ ! -e target/input && -f target/extra && $(tail -1 target/output) == end ]]
[[ -z $(git -C target status --porcelain) ]]

replay() {
  local target=$1
  git init -q "$target"
  git -C "$target" fetch -q "$tmp/target" "$(git -C "$tmp/target" rev-parse HEAD~4)"
  git -C "$target" checkout -q --detach FETCH_HEAD
  scripts/apply.sh "$target"
}

replay cached
[[ $(wc -l < "$CACHE_RUNS") == 1 ]]
[[ $(git -C target rev-parse HEAD^{tree}) == "$(git -C cached rev-parse HEAD^{tree})" ]]
[[ $(git -C cached show -s --format='%an <%ae> %ai %s%n%b' HEAD~2) == \
   "$(git -C target show -s --format='%an <%ae> %ai %s%n%b' HEAD~2)" ]]
[[ $(git -C cached show -s --format='%an <%ae> %s' HEAD~1) == 'unknown <unkn@wn.local> 00015-extra.patch.sh' ]]

# A script mtime change invalidates even if its contents do not change.
touch -d '2030-01-01 UTC' patches/a/00012-generate.patch.sh
replay changed_script
[[ $(wc -l < "$CACHE_RUNS") == 2 ]]

# Only the script mtime matters, even when the script contents change.
echo '# edited' >> patches/a/00012-generate.patch.sh
touch -d '2030-01-01 UTC' patches/a/00012-generate.patch.sh
echo input > patches/a/support.txt
replay changed_support
[[ $(wc -l < "$CACHE_RUNS") == 2 ]]
cat >> patches/z/0001-start.patch <<'EOF'
diff --git a/earlier b/earlier
new file mode 100644
--- /dev/null
+++ b/earlier
@@ -0,0 +1 @@
+different tree
EOF
replay changed_tree
[[ $(wc -l < "$CACHE_RUNS") == 2 ]]

# Restoring an older script timestamp also invalidates the cache.
touch -d '2020-01-01 UTC' patches/a/00012-generate.patch.sh
replay older_script
[[ $(wc -l < "$CACHE_RUNS") == 3 ]]

mkdir applied
mv patches/{a,z} applied/
printf 'touch partial\nexit 42\n' > patches/0003-fail.patch.sh
echo 'touch unexpected' > patches/0004-next.patch.sh
before=$(git -C target rev-parse HEAD)
result=0
scripts/apply.sh target || result=$?
[[ $result == 42 && -f target/partial && ! -e target/unexpected ]]
[[ $(git -C target rev-parse HEAD) == "$before" ]]
git -C target diff --cached --quiet
result=0
scripts/apply.sh target || result=$?
[[ $result == 1 && -f target/partial ]]

# A historical entry whose entire diff was omitted keeps its commit metadata.
mkdir -p empty-series/patches
cat > empty-series/patches/0001-empty.patch <<'EOF'
From: Original Author <original@example.org>
Date: Tue, 1 Dec 2026 10:00:00 +0000
Subject: historical entry

The original change was omitted.
EOF
git init -q empty-target
git -C empty-target commit -qm base --allow-empty
PATCHES_DIR="$tmp/empty-series/patches" scripts/apply.sh empty-target
[[ $(git -C empty-target rev-parse HEAD^{tree}) == "$(git -C empty-target rev-parse HEAD~1^{tree})" ]]
[[ $(git -C empty-target show -s --format='%an <%ae> %s' HEAD) == 'Original Author <original@example.org> historical entry' ]]
[[ $(git -C empty-target show -s --format=%b HEAD) == 'The original change was omitted.' ]]
