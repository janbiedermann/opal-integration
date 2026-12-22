#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified \
  https://raw.githubusercontent.com/nodeca/js-yaml/c76b837cacc69de6b86a0781db31a9bb7a193875/dist/js-yaml.js \
  19f4e0df27775fbac8dde8c6dca8e05b5f1aa2183b6973f8b07f51f0c8918fb6 "$tmp/js-yaml.js"
[[ ! -e stdlib/js-yaml-3-6-1.js ]] || { echo 'js-yaml destination already exists' >&2; exit 1; }
cp "$tmp/js-yaml.js" stdlib/js-yaml-3-6-1.js
git add -f stdlib/js-yaml-3-6-1.js

cat <<'EOF'
From: Jan Biedermann <jan@biedermann.technology>
Date: Tue, 6 Oct 2026 15:45:46 +0000
Subject: payload: import js-yaml 3.6.1 distribution

Extracted from the adapted first-parent diff of original merge
cf05a10588bfbc654c2e27e92819d67e00452f6b. The local bundle
adaptations and YAML integration follow separately.
EOF
