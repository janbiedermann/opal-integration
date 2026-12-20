#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
url=https://registry.npmjs.org/chrome-remote-interface/-/chrome-remote-interface-0.34.0.tgz
curl -fsSL "$url" -o "$tmp/package.tgz"
echo '9177902ab13f2e131d361b4269506416ffa26e8776d4ecaec88b929887eed2da  '"$tmp/package.tgz" | sha256sum -c - >&2
mkdir "$tmp/unpacked"
tar -xzf "$tmp/package.tgz" -C "$tmp/unpacked"

git rm -r -q lib/opal/cli_runners/node_modules/chrome-remote-interface
mkdir -p lib/opal/dependencies/node_modules
mv "$tmp/unpacked/package" lib/opal/dependencies/node_modules/chrome-remote-interface
chmod 755 lib/opal/dependencies/node_modules/chrome-remote-interface/bin/client.js
git add -f lib/opal/dependencies/node_modules/chrome-remote-interface

echo 'Subject: payload: vendor chrome-remote-interface 0.34.0'
