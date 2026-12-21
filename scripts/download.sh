#!/usr/bin/env bash
# Source this helper and call download_verified URL SHA256 DESTINATION.
download_verified() (
  set -euo pipefail
  local url=$1 checksum=$2 destination=$3 root cache_file staged
  root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
  [[ $checksum =~ ^[0-9a-f]{64}$ ]] || { echo "Invalid SHA-256: $checksum" >&2; exit 1; }
  mkdir -p "$root/tmp/downloads"
  cache_file="$root/tmp/downloads/$checksum"
  if [[ -f $cache_file ]] && echo "$checksum  $cache_file" | sha256sum -c - >/dev/null 2>&1; then
    cp "$cache_file" "$destination"
    return
  fi
  staged=$(mktemp "$root/tmp/downloads/.download.XXXXXXXX")
  trap 'rm -f "$staged"' EXIT
  curl -fsSL "$url" -o "$staged"
  echo "$checksum  $staged" | sha256sum -c - >&2
  mv -f "$staged" "$cache_file"
  cp "$cache_file" "$destination"
)
