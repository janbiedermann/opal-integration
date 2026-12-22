#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/activation_request.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/best_set.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/composed_set.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/current_set.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/dependency_request.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/incompatibility.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/index_set.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/index_specification.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/installed_specification.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/installer_set.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/local_specification.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/requirement_list.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/set.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/spec_specification.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/specification.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/resolver/strategy.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/spec_fetcher.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
rubygems/resolver.rb
rubygems/resolver/activation_request.rb
rubygems/resolver/best_set.rb
rubygems/resolver/composed_set.rb
rubygems/resolver/current_set.rb
rubygems/resolver/dependency_request.rb
rubygems/resolver/incompatibility.rb
rubygems/resolver/index_set.rb
rubygems/resolver/index_specification.rb
rubygems/resolver/installed_specification.rb
rubygems/resolver/installer_set.rb
rubygems/resolver/local_specification.rb
rubygems/resolver/requirement_list.rb
rubygems/resolver/set.rb
rubygems/resolver/spec_specification.rb
rubygems/resolver/specification.rb
rubygems/resolver/strategy.rb
rubygems/spec_fetcher.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Mon, 19 Oct 2026 07:53:37 +0000
Subject: vendor pristine RubyGems source for 0220

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
