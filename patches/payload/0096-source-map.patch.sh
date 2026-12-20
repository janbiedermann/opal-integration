#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL https://registry.npmjs.org/source-map/-/source-map-0.6.1.tgz -o "$tmp/source-map.tgz"
echo 'bdbca10d17ff5a5802d5acfc7b2f22f9f9bf587632a95650d3c5f513c7092b86  '"$tmp/source-map.tgz" | sha256sum -c - >&2
tar -xzf "$tmp/source-map.tgz" -C "$tmp"
mkdir -p lib/opal/dependencies/node_modules
mv "$tmp/package" lib/opal/dependencies/node_modules/source-map
git add -f lib/opal/dependencies/node_modules/source-map

echo 'Subject: payload: vendor source-map 0.6.1'
