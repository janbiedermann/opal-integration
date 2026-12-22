#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/definition.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/gem_version_promoter.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/lockfile_generator.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source/rubygems_aggregate.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/worker.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
bundler/definition.rb
bundler/gem_version_promoter.rb
bundler/lockfile_generator.rb
bundler/source/rubygems_aggregate.rb
bundler/worker.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Thu, 22 Oct 2026 09:15:04 +0000
Subject: vendor pristine Bundler source for 0252

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
