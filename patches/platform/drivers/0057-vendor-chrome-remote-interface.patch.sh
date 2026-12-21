#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# The 0.33.3 npm release includes the exact bundled JS and MIT license
# committed in original platform merge cf05a10588bfbc654c2e27e92819d67e00452f6b.
# Other package files are unchanged by that merge and must remain untouched.
dir=lib/opal/dependencies/node_modules/chrome-remote-interface
for file in LICENSE README.md chrome-remote-interface.js package.json; do
  [[ -f $dir/$file && ! -L $dir/$file ]] || { echo "Expected regular file: $dir/$file" >&2; exit 1; }
done
sha256sum -c - >&2 <<EOF
eb49fad989e687e5d38a346af2333d7c0b790f360daff80ffb6e6f892c9ebf28  $dir/LICENSE
d34c09bdc12e9146697bfb76d46ffb28b6adcc4fe1d22503587aad569aa8ffd7  $dir/README.md
fed9f67328bdc0f13af8455954db43ec5b3cd1345cb9443019a627c5493c0ee7  $dir/chrome-remote-interface.js
cf8b9eb33256781e5e05ddee4b3a4f5d59ff7d27c6ced92cdd9a38d761845d43  $dir/package.json
EOF

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://registry.npmjs.org/chrome-remote-interface/-/chrome-remote-interface-0.33.3.tgz \
  18b71d96b4d6a412787a1701c69a715fb4096041fe67c65ea24da38050849a09 "$tmp/package.tgz"
tar -xzf "$tmp/package.tgz" -C "$tmp" \
  package/LICENSE package/README.md package/chrome-remote-interface.js package/package.json
for file in LICENSE README.md chrome-remote-interface.js package.json; do
  install -m 644 "$tmp/package/$file" "$dir/$file"
done
git add -f -- "$dir/LICENSE" "$dir/README.md" "$dir/chrome-remote-interface.js" "$dir/package.json"

cat <<'EOF'
From: Jan Biedermann <jan@biedermann.technology>
Date: Tue, 6 Oct 2026 15:45:46 +0000
Subject: dependencies: vendor Chrome remote interface 0.33.3

Extracted from original platform merge cf05a10588bfbc654c2e27e92819d67e00452f6b.
EOF
