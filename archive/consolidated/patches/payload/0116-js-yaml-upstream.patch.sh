#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL https://codeload.github.com/nodeca/js-yaml/tar.gz/cb62b2dbbaa0b3e7379d83a5d69d8d52d21b6efb -o "$tmp/js-yaml.tgz"
echo '2ec01ab2c0ad1ab42f77e5be0b437e05f6aef8a278b1c5b6aeb8f560bb006d88  '"$tmp/js-yaml.tgz" | sha256sum -c - >&2
mkdir "$tmp/js-yaml"
tar -xzf "$tmp/js-yaml.tgz" -C "$tmp/js-yaml" --strip-components=1
rm "$tmp/js-yaml/.github/funding.json" "$tmp/js-yaml/.github/workflows/ci.yml" "$tmp/js-yaml/.gitignore"
rmdir "$tmp/js-yaml/.github/workflows" "$tmp/js-yaml/.github"
find "$tmp/js-yaml" -type f -exec chmod 644 {} +
mkdir -p stdlib/dependencies
mv "$tmp/js-yaml" stdlib/dependencies/js-yaml

curl -fsSL https://registry.npmjs.org/ws/-/ws-8.22.1.tgz -o "$tmp/ws.tgz"
echo 'a5cdb19c7090b816ffc109b6d928d352aa2bce73e38f73bd9678d484a62d2f75  '"$tmp/ws.tgz" | sha256sum -c - >&2
tar -xzf "$tmp/ws.tgz" -C "$tmp"
mv "$tmp/package" stdlib/dependencies/ws
git add -f stdlib/dependencies/js-yaml stdlib/dependencies/ws

echo 'Subject: payload: import upstream js-yaml and ws'
