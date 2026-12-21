#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://registry.npmjs.org/ws/-/ws-8.22.1.tgz \
  a5cdb19c7090b816ffc109b6d928d352aa2bce73e38f73bd9678d484a62d2f75 "$tmp/ws.tgz"
tar -xzf "$tmp/ws.tgz" -C "$tmp"
mkdir -p stdlib/dependencies/ws
cp -a "$tmp/package/." stdlib/dependencies/ws/
git add -f stdlib/dependencies/ws

echo 'Subject: payload: import upstream ws'
