#!/usr/bin/env bash
# Exercise mixed series in an isolated repository.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"/{scripts,patches/a,patches/z,patches/FOLLOWUP/nested}
cp "$(dirname "$0")/"{apply,download}.sh "$tmp/scripts/"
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
echo 'exit 99' > patches/FOLLOWUP/nested/00016-not-applied.patch.sh
echo 'not a patch' > patches/FOLLOWUP/00017-not-applied.patch
echo ignored > patches/FOLLOWUP/support.txt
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

# Follow-up inputs, including nested scripts, do not participate in replay or cache keys.
echo changed > patches/FOLLOWUP/support.txt
replay followup_changed
[[ $(wc -l < "$CACHE_RUNS") == 1 ]]
[[ $(git -C target rev-parse HEAD^{tree}) == "$(git -C followup_changed rev-parse HEAD^{tree})" ]]
if PATCHES_DIR="$tmp/patches/FOLLOWUP/nested" scripts/apply.sh followup_changed; then
  echo 'FOLLOWUP must not be used as the active series' >&2
  exit 1
fi

# A damaged cached result must be regenerated rather than applied.
result_cache=$(find tmp/patch_sh/a/00012-generate.patch.results -name '*.patch' -print -quit)
printf 'damaged\n' > "$result_cache"
replay corrupt_result
[[ $(wc -l < "$CACHE_RUNS") == 2 ]]

# A script mtime change invalidates even if its contents do not change.
touch -d '2030-01-01 UTC' patches/a/00012-generate.patch.sh
replay changed_script
[[ $(wc -l < "$CACHE_RUNS") == 3 ]]

# Script contents and auxiliary inputs invalidate even with an unchanged mtime.
echo '# edited' >> patches/a/00012-generate.patch.sh
touch -d '2030-01-01 UTC' patches/a/00012-generate.patch.sh
echo input > patches/a/support.txt
replay changed_support
[[ $(wc -l < "$CACHE_RUNS") == 4 ]]
sed -i 's/^+start$/+changed source/' patches/z/0001-start.patch
sed -i 's/^ start$/ changed source/' patches/a/0002-end.patch
replay changed_tree
[[ $(wc -l < "$CACHE_RUNS") == 5 ]]
[[ $(head -1 changed_tree/output) == 'changed source' ]]

# Restoring an older script timestamp also invalidates the cache.
touch -d '2020-01-01 UTC' patches/a/00012-generate.patch.sh
replay older_script
[[ $(wc -l < "$CACHE_RUNS") == 6 ]]

# Renaming an auxiliary file invalidates the result even when bytes are unchanged.
mv patches/a/support.txt patches/a/descriptive-support.txt
replay renamed_support
[[ $(wc -l < "$CACHE_RUNS") == 7 ]]
replay renamed_support_cached
[[ $(wc -l < "$CACHE_RUNS") == 7 ]]
[[ $(git -C older_script rev-parse HEAD^{tree}) == "$(git -C renamed_support_cached rev-parse HEAD^{tree})" ]]

# A verified download survives result-cache invalidation and failed downloads
# or corrupt cached bytes cannot be reused.
mkdir -p download-patches fake-bin
export DOWNLOAD_COUNT="$tmp/download-count" DOWNLOAD_PAYLOAD="$tmp/payload"
printf 'verified payload\n' > "$DOWNLOAD_PAYLOAD"
checksum=$(sha256sum "$DOWNLOAD_PAYLOAD" | cut -d' ' -f1)
export DOWNLOAD_CHECKSUM=$checksum
cat > fake-bin/curl <<'EOF'
#!/usr/bin/env bash
set -eu
echo request >> "$DOWNLOAD_COUNT"
cp "$DOWNLOAD_PAYLOAD" "$4"
[[ ${DOWNLOAD_FAIL:-0} == 0 ]]
EOF
chmod +x fake-bin/curl
export PATH="$tmp/fake-bin:$PATH"
cat > download-patches/0001-download.patch.sh <<'EOF'
set -eu
source "$PATCH_DOWNLOAD_HELPER"
download_verified https://example.invalid/archive "$DOWNLOAD_CHECKSUM" archive
echo run >> "$CACHE_RUNS"
EOF
export PATCHES_DIR="$tmp/download-patches"
replay download_first
replay download_hit
[[ $(wc -l < "$DOWNLOAD_COUNT") == 1 && $(wc -l < "$CACHE_RUNS") == 8 ]]
touch -d '2031-01-01 UTC' download-patches/0001-download.patch.sh
replay download_regenerated
[[ $(wc -l < "$DOWNLOAD_COUNT") == 1 && $(wc -l < "$CACHE_RUNS") == 9 ]]
printf corrupt > "tmp/downloads/$checksum"
touch -d '2032-01-01 UTC' download-patches/0001-download.patch.sh
replay download_recovered
[[ $(wc -l < "$DOWNLOAD_COUNT") == 2 && $(wc -l < "$CACHE_RUNS") == 10 ]]
rm "tmp/downloads/$checksum"
touch -d '2033-01-01 UTC' download-patches/0001-download.patch.sh
export DOWNLOAD_FAIL=1
result=0
replay download_failed || result=$?
[[ $result != 0 && ! -e tmp/downloads/$checksum ]]
unset DOWNLOAD_FAIL
replay download_retry
[[ $(wc -l < "$DOWNLOAD_COUNT") == 4 && $(wc -l < "$CACHE_RUNS") == 11 ]]
rm "tmp/downloads/$checksum"
printf 'wrong bytes\n' > "$DOWNLOAD_PAYLOAD"
touch -d '2034-01-01 UTC' download-patches/0001-download.patch.sh
result=0
replay download_bad_checksum || result=$?
[[ $result != 0 && ! -e tmp/downloads/$checksum ]]
unset PATCHES_DIR

mkdir applied
mv patches/{a,z} applied/
printf 'touch partial\nexit 42\n' > patches/0003-fail.patch.sh
echo 'touch unexpected' > patches/0004-next.patch.sh
before=$(git -C target rev-parse HEAD)
result=0
scripts/apply.sh target || result=$?
[[ $result == 42 && -f target/partial && ! -e target/unexpected ]]
[[ ! -d tmp/patch_sh/0003-fail.patch.results ]]
[[ $(git -C target rev-parse HEAD) == "$before" ]]
git -C target diff --cached --quiet
result=0
scripts/apply.sh target || result=$?
[[ $result == 1 && -f target/partial ]]
