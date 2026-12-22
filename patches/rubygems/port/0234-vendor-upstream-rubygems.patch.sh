#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# RubyGems and Bundler share the v4.1.0.beta2 source release.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=2 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/command.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/command_manager.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/commands/help_command.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/commands/install_command.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/commands/uninstall_command.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/gem_runner.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/install_update_options.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/local_remote_options.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendored_optparse.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/version_option.rb
while IFS= read -r path; do
  [[ ! -e "stdlib/$path" ]] || { echo "Destination exists: stdlib/$path" >&2; exit 1; }
  mkdir -p "$(dirname "stdlib/$path")"
  cp -p "$tmp/$path" "stdlib/$path"
done <<'FILES'
rubygems/command.rb
rubygems/command_manager.rb
rubygems/commands/help_command.rb
rubygems/commands/install_command.rb
rubygems/commands/uninstall_command.rb
rubygems/gem_runner.rb
rubygems/install_update_options.rb
rubygems/local_remote_options.rb
rubygems/vendored_optparse.rb
rubygems/version_option.rb
FILES

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Wed, 21 Oct 2026 20:38:37 +0000
Subject: vendor pristine RubyGems source for 0234

Import files from RubyGems v4.1.0.beta2, commit
f8b8b0283c5594fea27496e810c60cf851624561. The adjacent patch retains
the original Opal adaptations and tests; upstream licenses are retained
in patches/rubygems/port/.
EOF
