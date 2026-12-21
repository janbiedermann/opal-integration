#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/nodeca/js-yaml/tar.gz/cb62b2dbbaa0b3e7379d83a5d69d8d52d21b6efb \
  2ec01ab2c0ad1ab42f77e5be0b437e05f6aef8a278b1c5b6aeb8f560bb006d88 "$tmp/js-yaml.tgz"
mkdir "$tmp/js-yaml"
tar -xzf "$tmp/js-yaml.tgz" -C "$tmp/js-yaml" --strip-components=1
rm "$tmp/js-yaml/.github/funding.json" "$tmp/js-yaml/.github/workflows/ci.yml" "$tmp/js-yaml/.gitignore"
rmdir "$tmp/js-yaml/.github/workflows" "$tmp/js-yaml/.github"
find "$tmp/js-yaml" -type f -exec chmod 644 {} +
mkdir -p stdlib/dependencies
mv "$tmp/js-yaml" stdlib/dependencies/js-yaml
git add -f stdlib/dependencies/js-yaml

echo 'Subject: payload: import upstream js-yaml'
