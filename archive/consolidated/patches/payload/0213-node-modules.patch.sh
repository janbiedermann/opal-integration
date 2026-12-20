#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
destination=lib/opal/dependencies/node_modules
old=lib/opal/cli_runners/node_modules
mkdir -p "$destination/@jridgewell" "$destination/.bin"

fetch_package() {
  local name=$1 version=$2 checksum=$3 scope=${4:-}
  local prefix=
  if [[ -n $scope ]]; then prefix="$scope/"; fi
  curl -fsSL "https://registry.npmjs.org/${prefix}${name}/-/${name}-${version}.tgz" -o "$tmp/package.tgz"
  echo "$checksum  $tmp/package.tgz" | sha256sum -c - >&2
  tar -xzf "$tmp/package.tgz" -C "$tmp"
  mv "$tmp/package" "$destination/${prefix}${name}"
}

fetch_package gen-mapping 0.3.13 bc16f658c1f6d63e0c8738ab881d03f49f1955d8f853cdcb8f7d315cf62f0082 @jridgewell
fetch_package resolve-uri 3.1.2 db52f9f62558baab13353dd39e3200750fc33e6a129a575b46226f493776e230 @jridgewell
fetch_package source-map 0.3.11 002115a6e70a202b154333b911f30575aa0164e865a83fb1c766047a579d3ce5 @jridgewell
fetch_package sourcemap-codec 1.6.0 f30a35f6af8c347d01b8ff2f8662272f7d986cf21b916704d86c249a90b97e25 @jridgewell
fetch_package trace-mapping 0.3.31 c64c71a119630d5abe8246889edf334b2ca9ddad094e20d623332956b1453ccf @jridgewell
fetch_package buffer-from 1.1.2 9c2b03d59eca8f463a1927e07273ddaa87785fe3f61626c42b005540e962e343
fetch_package source-map-support 0.5.21 5d9b04ef3e6824fdcf91cfcc03ab427fae486bc6859735805593f51b3554f636
mv "$old/commander" "$destination/commander"
mv "$old/.bin/chrome-remote-interface" "$destination/.bin/chrome-remote-interface"
ln -s ../acorn/bin/acorn "$destination/.bin/acorn"
ln -s ../terser/bin/terser "$destination/.bin/terser"
git add -f "$destination"

echo 'Subject: payload: vendor source map dependencies and relocate commander'
