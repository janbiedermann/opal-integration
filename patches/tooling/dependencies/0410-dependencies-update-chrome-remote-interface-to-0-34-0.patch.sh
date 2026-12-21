#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://registry.npmjs.org/chrome-remote-interface/-/chrome-remote-interface-0.34.0.tgz \
  9177902ab13f2e131d361b4269506416ffa26e8776d4ecaec88b929887eed2da "$tmp/chrome.tgz"
tar -xzf "$tmp/chrome.tgz" -C "$tmp"
dir=lib/opal/dependencies/node_modules/chrome-remote-interface
rm -rf "$dir"
mkdir -p "$dir"
cp -a "$tmp/package/." "$dir/"
git apply "$(dirname "$0")/0410-chrome-lockfiles.diff"
git add -f "$dir" lib/opal/dependencies/node_modules/.package-lock.json

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Sat, 31 Oct 2026 16:55:01 +0000
Subject: dependencies: update chrome-remote-interface to 0.34.0

The 0.33.3 -> 0.34.0 change only moves ProtocolError into lib/errors.js
and exports it: same API and same transitive deps. Both matrices pass
with it: the full Node suite and the Chrome runner suites (mspec_opal,
mspec_ruby, minitest_cruby).
EOF
