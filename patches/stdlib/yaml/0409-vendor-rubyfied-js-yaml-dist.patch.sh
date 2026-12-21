#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# The original Opal commit contains the fork's prebuilt distribution.
# Its source changes and the Opal integration follow in patch 04095.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/janbiedermann/opal/tar.gz/c8280cac3198c40d68d586e9afa78607aaea309c \
  c6b4cddd0554fd28890ca5abea4d0ab0c6826c2ca44e3fe86bd392899481e023 "$tmp/opal.tgz"
tar -xzf "$tmp/opal.tgz" -C "$tmp" --strip-components=4 \
  'opal-c8280cac3198c40d68d586e9afa78607aaea309c/stdlib/dependencies/js-yaml/dist'
mkdir -p stdlib/dependencies/js-yaml/dist
cp -a "$tmp/dist/." stdlib/dependencies/js-yaml/dist/
find stdlib/dependencies/js-yaml/dist -type f -exec chmod 644 {} +
git add -f stdlib/dependencies/js-yaml/dist

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Sat, 31 Oct 2026 16:44:44 +0000
Subject: payload: import Rubyfied js-yaml distribution
EOF
