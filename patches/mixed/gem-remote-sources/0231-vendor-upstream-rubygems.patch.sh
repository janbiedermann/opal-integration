#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/compact_index_client.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/compact_index_client/cache.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/compact_index_client/cache_file.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/compact_index_client/http_fetcher.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/compact_index_client/parser.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/compact_index_client/updater.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/openssl.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/api_set.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/api_set/gem_parser.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/api_specification.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/source_set.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
rubygems/compact_index_client.rb
rubygems/compact_index_client/cache.rb
rubygems/compact_index_client/cache_file.rb
rubygems/compact_index_client/http_fetcher.rb
rubygems/compact_index_client/parser.rb
rubygems/compact_index_client/updater.rb
rubygems/openssl.rb
rubygems/resolver/api_set.rb
rubygems/resolver/api_set/gem_parser.rb
rubygems/resolver/api_specification.rb
rubygems/resolver/source_set.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Wed, 21 Oct 2026 09:20:23 +0000
Subject: vendor pristine RubyGems source for 0231

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
