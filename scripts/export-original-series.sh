#!/usr/bin/env bash
# Export the original handle_rack first-parent history as individual patches.
set -euo pipefail

source_repo=${1:?usage: bash scripts/export-original-series.sh <opal-repository> <new-output-directory>}
output=${2:?usage: bash scripts/export-original-series.sh <opal-repository> <new-output-directory>}
base=abf15821c36dbc0fbc04ad53226deeb156c669d8
tip=952f69c29400186350dd3c50e158847833603982

git -C "$source_repo" cat-file -e "$base^{commit}"
git -C "$source_repo" cat-file -e "$tip^{commit}"
git -C "$source_repo" merge-base --is-ancestor "$base" "$tip"
if [[ -e $output ]]; then
  echo "Output path already exists: $output" >&2
  exit 1
fi
mkdir -p "$output"
output=$(cd "$output" && pwd)

git -C "$source_repo" rev-list --first-parent --reverse "$base..$tip" > "$output/commits.txt"
number=0
while IFS= read -r commit; do
  number=$((number + 1))
  printf -v filename '%04d-%s.patch' "$number" "$commit"
  git -C "$source_repo" show --format=email --first-parent -m --binary \
    --full-index --no-ext-diff --no-renames "$commit" > "$output/$filename"
done < "$output/commits.txt"

printf 'Exported %s first-parent patches to %s\n' "$number" "$output"
