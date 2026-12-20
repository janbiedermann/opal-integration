#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL https://registry.npmjs.org/acorn/-/acorn-8.19.0.tgz -o "$tmp/acorn.tgz"
echo 'c6fad21ffa1f2ba20338bf1dde1de911c2093c1aaf7b3af17c477661bd3bfaaf  '"$tmp/acorn.tgz" | sha256sum -c - >&2
tar -xzf "$tmp/acorn.tgz" -C "$tmp"
mkdir -p lib/opal/dependencies/node_modules
mv "$tmp/package" lib/opal/dependencies/node_modules/acorn
chmod 644 lib/opal/dependencies/node_modules/acorn/bin/acorn
git add -f lib/opal/dependencies/node_modules/acorn

echo 'Subject: payload: vendor acorn 8.19.0'
