#!/usr/bin/env bash
set -euo pipefail

# The 133 upstream files that the Opal port uses. Upstream files omitted by
# the port are deliberately not imported.
revision=fca2eb331a577c8061e257e9ba92fc120c0e9362
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl -fsSL "https://codeload.github.com/rubygems/rubygems/tar.gz/$revision" -o "$tmp/source.tar.gz"
echo '94d678df4d9b5080c1328997de170c3b67f2d8a21b70ff75ff2d4b2095061df4  '"$tmp/source.tar.gz" | sha256sum -c - >&2
tar -xzf "$tmp/source.tar.gz" -C "$tmp"
source_dir="$tmp/rubygems-$revision/lib/rubygems"
while IFS= read -r path; do
  mkdir -p "stdlib/rubygems/$(dirname "$path")"
  cp "$source_dir/$path" "stdlib/rubygems/$path"
done < "$here/rubygems-files.txt"

echo 'Subject: gems: import selected RubyGems upstream files'
echo
echo "RubyGems upstream commit: $revision"
