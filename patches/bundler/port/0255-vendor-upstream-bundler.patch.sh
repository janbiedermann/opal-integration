#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/environment_preserver.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/installer.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/installer/gem_installer.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/installer/parallel_installer.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/installer/standalone.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/process_lock.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/rubygems_gem_installer.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/source/path/installer.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/ui.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/ui/rg_proxy.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/bundler/ui/shell.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
bundler/environment_preserver.rb
bundler/installer.rb
bundler/installer/gem_installer.rb
bundler/installer/parallel_installer.rb
bundler/installer/standalone.rb
bundler/process_lock.rb
bundler/rubygems_gem_installer.rb
bundler/source/path/installer.rb
bundler/ui.rb
bundler/ui/rg_proxy.rb
bundler/ui/shell.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Thu, 22 Oct 2026 12:27:22 +0000
Subject: vendor pristine Bundler source for 0255

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
