#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/assignment.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/basic_package_source.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/failure_writer.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/incompatibility.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/package.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/partial_solution.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/rubygems.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/solve_failure.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/static_package_source.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/strategy.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/term.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/version.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/version_constraint.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/version_range.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/version_solver.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/pub_grub/lib/pub_grub/version_union.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendored_pub_grub.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
rubygems/vendor/pub_grub/lib/pub_grub.rb
rubygems/vendor/pub_grub/lib/pub_grub/assignment.rb
rubygems/vendor/pub_grub/lib/pub_grub/basic_package_source.rb
rubygems/vendor/pub_grub/lib/pub_grub/failure_writer.rb
rubygems/vendor/pub_grub/lib/pub_grub/incompatibility.rb
rubygems/vendor/pub_grub/lib/pub_grub/package.rb
rubygems/vendor/pub_grub/lib/pub_grub/partial_solution.rb
rubygems/vendor/pub_grub/lib/pub_grub/rubygems.rb
rubygems/vendor/pub_grub/lib/pub_grub/solve_failure.rb
rubygems/vendor/pub_grub/lib/pub_grub/static_package_source.rb
rubygems/vendor/pub_grub/lib/pub_grub/strategy.rb
rubygems/vendor/pub_grub/lib/pub_grub/term.rb
rubygems/vendor/pub_grub/lib/pub_grub/version.rb
rubygems/vendor/pub_grub/lib/pub_grub/version_constraint.rb
rubygems/vendor/pub_grub/lib/pub_grub/version_range.rb
rubygems/vendor/pub_grub/lib/pub_grub/version_solver.rb
rubygems/vendor/pub_grub/lib/pub_grub/version_union.rb
rubygems/vendored_pub_grub.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Mon, 19 Oct 2026 06:58:56 +0000
Subject: vendor pristine RubyGems source for 0219

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
