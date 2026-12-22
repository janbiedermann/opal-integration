#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/checksum.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/lockfile_parser.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/plugin.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/ruby_version.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/rubygems_integration.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source/gemspec.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source/git.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source/metadata.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source/path.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source/rubygems.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source_list.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source_map.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/ui/silent.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/uri_credentials_filter.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/uri_normalizer.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
bundler/checksum.rb
bundler/lockfile_parser.rb
bundler/plugin.rb
bundler/ruby_version.rb
bundler/rubygems_integration.rb
bundler/source.rb
bundler/source/gemspec.rb
bundler/source/git.rb
bundler/source/metadata.rb
bundler/source/path.rb
bundler/source/rubygems.rb
bundler/source_list.rb
bundler/source_map.rb
bundler/ui/silent.rb
bundler/uri_credentials_filter.rb
bundler/uri_normalizer.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Thu, 22 Oct 2026 07:30:49 +0000
Subject: vendor pristine Bundler source for 0249

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
