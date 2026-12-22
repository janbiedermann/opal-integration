#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://registry.npmjs.org/seedrandom/-/seedrandom-3.0.5.tgz \
  f217e14961edb2a61f23b3eaee7477578021f0db15f69941a866e9f55e518544 "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" package/seedrandom.js
file=opal/corelib/random/seedrandom.js.rb
[[ $(git hash-object "$file") == d9ca13c0dd1888b3e62789ea49dbcee9dc519748 ]] || {
  echo "Unexpected existing $file" >&2; exit 1;
}
# Preserve the surrounding Opal wrapper; indent the pristine JS into %x{}.
{
  head -n 7 "$file"
  sed '/./s/^/    /' "$tmp/package/seedrandom.js"
  tail -n +19 "$file"
} > "$tmp/result"
cat "$tmp/result" > "$file"

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Thu, 29 Oct 2026 17:08:20 +0000
Subject: vendor pristine seedrandom 3.0.5

Replace the old embedded implementation with the npm 3.0.5 source,
retaining its license and the existing Opal wrapper. The following
patch contains Opal's adaptations.
EOF
