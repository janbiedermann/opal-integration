#!/usr/bin/env bash
# Apply the whole patch series to an Opal checkout at the base commit.
#   ./scripts/apply.sh /path/to/opal-checkout
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
patches=$(cd "${PATCHES_DIR:-$root/patches}" && pwd)
case "$patches/" in
  */FOLLOWUP/*) echo "FOLLOWUP patches must be applied separately with git am" >&2; exit 1 ;;
esac
cache="$root/tmp/patch_sh"
target=${1:?usage: ./scripts/apply.sh <opal-checkout-dir>}
cd "$target"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mailbox=$tmp/series

# In byte order, '-' precedes digits, so 0001- sorts before 00012-.
find "$patches" -path "$patches/FOLLOWUP" -prune -o \
  -type f \( -name '[0-9]*.patch' -o -name '[0-9]*.patch.sh' \) \
  -printf '%f\t%p\n' | LC_ALL=C sort > "$tmp/order"

normalize_mail() {
  local name=$1
  LC_ALL=C awk -v name="$name" '
    function headers() {
      if (!author) print "From: unknown <unkn@wn.local>"
      if (!subject) print "Subject: " name
      print ""
      body = 1
    }
    NR == 1 && /^From / { next }
    !body && /^#/ { next }
    !body && /^Author: / { sub(/^Author:/, "From:") }
    !body && /^From: / { author = 1 }
    !body && /^Subject: / { subject = 1 }
    !body && /^$/ { headers(); next }
    !body && /^diff --git / { headers() }
    { print }
    END { if (!body) headers() }
  ' "$2"
}

apply_mailbox() {
  if [[ -s $mailbox ]]; then
    git am --keep-cr "$mailbox"
    : > "$mailbox"
  fi
}

apply_script() {
  local name=$1 path=$2 status before author email date subject cache_dir cache_file key checksum
  status=$(git status --porcelain --untracked-files=normal)
  if [[ -n $status ]]; then
    echo "Cannot run $name: target checkout is not clean" >&2
    exit 1
  fi
  before=$(git rev-parse HEAD)
  cache_dir="$cache/${path#"$patches"/}"
  cache_dir=${cache_dir%.sh}.results
  key=$(
    {
      printf 'patch-sh-cache-v2\n%s\n' "$(git rev-parse HEAD^{tree})"
      stat -c '%y' "$path"
      sha256sum "$path"
      if [[ -f $root/scripts/download.sh ]]; then sha256sum "$root/scripts/download.sh"; fi
      find "$patches" -path "$patches/FOLLOWUP" -prune -o \
        -type f ! -name '*.patch' ! -name '*.patch.sh' -print0 |
        LC_ALL=C sort -z | xargs -0 -r sha256sum
    } | sha256sum | cut -d' ' -f1
  )
  cache_file="$cache_dir/$key.patch"
  if [[ -f $cache_file && -f $cache_file.sha256 ]]; then
    cp "$cache_file" "$tmp/cached-input.patch"
    checksum=$(sha256sum "$tmp/cached-input.patch" | cut -d' ' -f1)
    if [[ $(cat "$cache_file.sha256") == "$checksum" ]]; then
      echo "Using cached patch: $name" >&2
      git am --keep-cr "$tmp/cached-input.patch"
      return
    fi
  fi
  echo "Running: $name" >&2
  PATCH_DOWNLOAD_HELPER="$root/scripts/download.sh" bash "$path" </dev/null > "$tmp/metadata"
  if [[ $(git rev-parse HEAD) != "$before" ]]; then
    echo "$name changed HEAD; scripts must leave committing to apply.sh" >&2
    exit 1
  fi
  normalize_mail "$name" "$tmp/metadata" |
    git mailinfo "$tmp/body" "$tmp/diff" > "$tmp/headers"
  if [[ -s $tmp/diff ]]; then
    echo "$name: stdout must contain metadata only, not a diff" >&2
    exit 1
  fi
  author=$(sed -n 's/^Author: //p' "$tmp/headers")
  email=$(sed -n 's/^Email: //p' "$tmp/headers")
  date=$(sed -n 's/^Date: //p' "$tmp/headers")
  subject=$(sed -n 's/^Subject: //p' "$tmp/headers")
  git add -A
  { printf '%s\n\n' "$subject"; cat "$tmp/body"; } |
    git commit --author="$author <$email>" ${date:+"--date=$date"} -F -
  # Cache the script's original metadata, so absent author dates still default
  # to the time of application, rather than the time the cache was generated.
  {
    normalize_mail "$name" "$tmp/metadata"
    printf '\n'
    git diff --binary --full-index --no-ext-diff --no-renames "$before" HEAD --
  } > "$tmp/cached.patch"
  mkdir -p "$cache_dir"
  local staged
  staged=$(mktemp "$cache_dir/.patch.XXXXXXXX")
  cp "$tmp/cached.patch" "$staged"
  mv -f "$staged" "$cache_file"
  staged=$(mktemp "$cache_dir/.checksum.XXXXXXXX")
  sha256sum "$tmp/cached.patch" | cut -d' ' -f1 > "$staged"
  mv -f "$staged" "$cache_file.sha256"
}

# Each script needs the tree produced by all earlier patches.
while IFS=$'\t' read -r name path; do
  if [[ $name == *.patch.sh ]]; then
    apply_mailbox
    apply_script "$name" "$path"
  else
    {
      printf 'From %040d Mon Sep 17 00:00:00 2001\n' 0
      normalize_mail "$name" "$path"
      printf '\n'
    } >> "$mailbox"
  fi
done < "$tmp/order"
apply_mailbox

echo "done; run: git submodule update --init && git write-tree"
