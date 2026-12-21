#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
destination=lib/opal/dependencies/node_modules
mkdir -p "$destination/@jridgewell" "$destination/.bin"

fetch_package() {
  local name=$1 version=$2 checksum=$3 destination_path=$4 scope=${5:-}
  local prefix=
  if [[ -n $scope ]]; then prefix="$scope/"; fi
  download_verified "https://registry.npmjs.org/${prefix}${name}/-/${name}-${version}.tgz" "$checksum" "$tmp/package.tgz"
  tar -xzf "$tmp/package.tgz" -C "$tmp"
  mkdir -p "$(dirname "$destination_path")"
  mv "$tmp/package" "$destination_path"
}

fetch_package terser 5.51.2 e861b3a42eef7477ba7df38483fd0b802b4954637d396ca04316f26e30996d89 "$destination/terser"
fetch_package commander 2.20.3 3c02903de017a98d4dc3fe2bed4900beb0d04cf7b679dca0915fd8c759652b55 "$destination/terser/node_modules/commander"
fetch_package acorn 8.19.0 c6fad21ffa1f2ba20338bf1dde1de911c2093c1aaf7b3af17c477661bd3bfaaf "$destination/acorn"
fetch_package source-map 0.6.1 bdbca10d17ff5a5802d5acfc7b2f22f9f9bf587632a95650d3c5f513c7092b86 "$destination/source-map"
fetch_package gen-mapping 0.3.13 bc16f658c1f6d63e0c8738ab881d03f49f1955d8f853cdcb8f7d315cf62f0082 "$destination/@jridgewell/gen-mapping" @jridgewell
fetch_package resolve-uri 3.1.2 db52f9f62558baab13353dd39e3200750fc33e6a129a575b46226f493776e230 "$destination/@jridgewell/resolve-uri" @jridgewell
fetch_package source-map 0.3.11 002115a6e70a202b154333b911f30575aa0164e865a83fb1c766047a579d3ce5 "$destination/@jridgewell/source-map" @jridgewell
fetch_package sourcemap-codec 1.6.0 f30a35f6af8c347d01b8ff2f8662272f7d986cf21b916704d86c249a90b97e25 "$destination/@jridgewell/sourcemap-codec" @jridgewell
fetch_package trace-mapping 0.3.31 c64c71a119630d5abe8246889edf334b2ca9ddad094e20d623332956b1453ccf "$destination/@jridgewell/trace-mapping" @jridgewell
fetch_package buffer-from 1.1.2 9c2b03d59eca8f463a1927e07273ddaa87785fe3f61626c42b005540e962e343 "$destination/buffer-from"
fetch_package source-map-support 0.5.21 5d9b04ef3e6824fdcf91cfcc03ab427fae486bc6859735805593f51b3554f636 "$destination/source-map-support"

chmod 644 "$destination/terser/bin/"{terser,uglifyjs} "$destination/acorn/bin/acorn"
ln -s ../acorn/bin/acorn "$destination/.bin/acorn"
ln -s ../terser/bin/terser "$destination/.bin/terser"
git add -f "$destination"

echo 'Subject: payload: import minifier dependencies'
