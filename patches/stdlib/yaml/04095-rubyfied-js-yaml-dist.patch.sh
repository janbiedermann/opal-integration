#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# This is Opal's generated artifact, not an upstream js-yaml release. Require
# the complete historical source tree (including the lockfile and build script)
# before accepting it; the upstream source and local changes precede this step.
source_tree=$(
  git ls-tree -r HEAD -- stdlib/dependencies/js-yaml |
    LC_ALL=C grep -v $'\tstdlib/dependencies/js-yaml/dist/' | sha256sum | cut -d' ' -f1
)
[[ $source_tree == 49ebe3b89b80c19c79e79f72214f76e8941bfaf5061593e6a13cbfc051884896 ]] || {
  echo "Rubyfied js-yaml source differs from the artifact's build inputs" >&2
  exit 1
}
[[ ! -e stdlib/dependencies/js-yaml/dist ]] || {
  echo "Rubyfied js-yaml distribution already exists" >&2
  exit 1
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/janbiedermann/opal/tar.gz/c8280cac3198c40d68d586e9afa78607aaea309c \
  c6b4cddd0554fd28890ca5abea4d0ab0c6826c2ca44e3fe86bd392899481e023 "$tmp/opal.tgz"
tar -xzf "$tmp/opal.tgz" -C "$tmp" --strip-components=4 \
  'opal-c8280cac3198c40d68d586e9afa78607aaea309c/stdlib/dependencies/js-yaml/dist'
mkdir -p stdlib/dependencies/js-yaml/dist
cp -a "$tmp/dist/." stdlib/dependencies/js-yaml/dist/
find stdlib/dependencies/js-yaml/dist -type f -exec chmod 644 {} +
git add -f stdlib/dependencies/js-yaml/dist

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Sat, 31 Oct 2026 16:44:44 +0000
Subject: payload: add Opal's generated js-yaml distribution

Generated from the preceding locally modified source, not an upstream
distribution. The archive is pinned and the script checks its source tree.
EOF
