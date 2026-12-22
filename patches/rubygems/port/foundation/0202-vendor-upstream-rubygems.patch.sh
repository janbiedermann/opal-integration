#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/config_file.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/defaults.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/dependency.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/exceptions.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/name_tuple.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/path_support.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/platform.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/requirement.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/safe_yaml.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/version.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/yaml_serializer.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
rubygems.rb
rubygems/config_file.rb
rubygems/defaults.rb
rubygems/dependency.rb
rubygems/exceptions.rb
rubygems/name_tuple.rb
rubygems/path_support.rb
rubygems/platform.rb
rubygems/requirement.rb
rubygems/safe_yaml.rb
rubygems/version.rb
rubygems/yaml_serializer.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Sun, 18 Oct 2026 20:57:15 +0000
Subject: vendor pristine RubyGems source for 0202

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
