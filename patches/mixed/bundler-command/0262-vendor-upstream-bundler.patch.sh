#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/ci_detector.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/fetcher.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/fetcher/base.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/fetcher/compact_index.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/fetcher/connection_pools.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/fetcher/dependency.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/fetcher/downloader.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/fetcher/gem_remote_fetcher.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/fetcher/index.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/retry.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source/rubygems/remote.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
bundler/ci_detector.rb
bundler/fetcher.rb
bundler/fetcher/base.rb
bundler/fetcher/compact_index.rb
bundler/fetcher/connection_pools.rb
bundler/fetcher/dependency.rb
bundler/fetcher/downloader.rb
bundler/fetcher/gem_remote_fetcher.rb
bundler/fetcher/index.rb
bundler/retry.rb
bundler/source/rubygems/remote.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Thu, 22 Oct 2026 23:19:00 +0000
Subject: vendor pristine Bundler source for 0262

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
