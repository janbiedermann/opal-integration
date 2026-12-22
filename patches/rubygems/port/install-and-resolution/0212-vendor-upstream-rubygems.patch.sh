#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/dependency_list.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/deprecate.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/installer.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/source.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/source/installed.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/source/local.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/source/specific_file.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/source_list.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/uninstaller.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/uri.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/util/atomic_file_writer.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
rubygems/dependency_list.rb
rubygems/deprecate.rb
rubygems/installer.rb
rubygems/source.rb
rubygems/source/installed.rb
rubygems/source/local.rb
rubygems/source/specific_file.rb
rubygems/source_list.rb
rubygems/uninstaller.rb
rubygems/uri.rb
rubygems/util/atomic_file_writer.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Mon, 19 Oct 2026 03:13:23 +0000
Subject: vendor pristine RubyGems source for 0212

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
