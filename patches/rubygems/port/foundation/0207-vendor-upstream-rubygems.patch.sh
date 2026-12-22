#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/basic_specification.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/content_address.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/security.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/specification_record.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/stub_specification.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/text.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/user_interaction.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/util.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/util/licenses.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/win_platform.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
rubygems/basic_specification.rb
rubygems/content_address.rb
rubygems/security.rb
rubygems/specification_record.rb
rubygems/stub_specification.rb
rubygems/text.rb
rubygems/user_interaction.rb
rubygems/util.rb
rubygems/util/licenses.rb
rubygems/win_platform.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Sun, 18 Oct 2026 23:54:04 +0000
Subject: vendor pristine RubyGems source for 0207

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
