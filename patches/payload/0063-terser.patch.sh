#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
url=https://registry.npmjs.org/terser/-/terser-5.51.2.tgz
curl -fsSL "$url" -o "$tmp/package.tgz"
echo 'e861b3a42eef7477ba7df38483fd0b802b4954637d396ca04316f26e30996d89  '"$tmp/package.tgz" | sha256sum -c - >&2
mkdir "$tmp/unpacked"
tar -xzf "$tmp/package.tgz" -C "$tmp/unpacked"
mkdir -p lib/opal/dependencies/node_modules
mv "$tmp/unpacked/package" lib/opal/dependencies/node_modules/terser
chmod 644 lib/opal/dependencies/node_modules/terser/bin/{terser,uglifyjs}
curl -fsSL https://registry.npmjs.org/commander/-/commander-2.20.3.tgz -o "$tmp/commander.tgz"
echo '3c02903de017a98d4dc3fe2bed4900beb0d04cf7b679dca0915fd8c759652b55  '"$tmp/commander.tgz" | sha256sum -c - >&2
mkdir "$tmp/commander"
tar -xzf "$tmp/commander.tgz" -C "$tmp/commander"
mkdir -p lib/opal/dependencies/node_modules/terser/node_modules
mv "$tmp/commander/package" lib/opal/dependencies/node_modules/terser/node_modules/commander
git add -f lib/opal/dependencies/node_modules/terser

echo 'Subject: payload: vendor terser 5.51.2'
