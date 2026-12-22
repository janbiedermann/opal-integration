#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# RubyGems v4.1.0.beta2 vendors TSort 0.2.0.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=6 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/tsort/lib/tsort.rb
[[ ! -e stdlib/tsort.rb ]] || { echo 'Destination exists: stdlib/tsort.rb' >&2; exit 1; }
cp -p "$tmp/tsort.rb" stdlib/tsort.rb

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Sun, 18 Oct 2026 09:22:12 +0000
Subject: vendor pristine TSort from RubyGems

Import TSort 0.2.0 from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. Its license is retained
in patches/stdlib/tsort/LICENSE.txt; the following patch contains the
original namespace adaptation and tests.
EOF
