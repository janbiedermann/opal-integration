#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# RubyGems v4.1.0.beta2 vendors URI 1.1.2.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/rubygems/rubygems/tar.gz/f8b8b0283c5594fea27496e810c60cf851624561 \
  0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea "$tmp/source.tgz"
tar -xzf "$tmp/source.tgz" -C "$tmp" --strip-components=6 \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/uri/lib/uri.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/uri/lib/uri/common.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/uri/lib/uri/file.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/uri/lib/uri/generic.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/uri/lib/uri/http.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/uri/lib/uri/https.rb \
  rubygems-f8b8b0283c5594fea27496e810c60cf851624561/lib/rubygems/vendor/uri/lib/uri/rfc3986_parser.rb
[[ $(git hash-object stdlib/uri.rb) == 8b095f743f7fa0446acc6244a12bd102f8210257 ]] || {
  echo 'Unexpected existing stdlib/uri.rb' >&2; exit 1;
}
[[ ! -e stdlib/uri ]] || { echo 'Destination exists: stdlib/uri' >&2; exit 1; }
cp -p "$tmp/uri.rb" stdlib/uri.rb
cp -a "$tmp/uri" stdlib/uri

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Mon, 19 Oct 2026 01:31:28 +0000
Subject: vendor pristine URI from RubyGems

Import the files used by the port from URI 1.1.2 as vendored by
RubyGems v4.1.0.beta2, commit f8b8b0283c5594fea27496e810c60cf851624561.
The source license is retained in patches/stdlib/uri/COPYING.
The following patch retains the Opal adaptations and tests.
EOF
