#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# The original Opal import identifies this post-v1.18.0 upstream commit.
[[ ! -e stdlib/irb && ! -e stdlib/irb.rb ]] || {
  echo "IRB destination already exists" >&2
  exit 1
}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/ruby/irb/tar.gz/09ba7202c49b81dc7ebe774a7b7e50bf3950a162 \
  9f47622ad4eaa29762b1fd6db4c243f20f4d7ec04569de108cdca6f72fc8fe55 "$tmp/irb.tgz"
tar -xzf "$tmp/irb.tgz" -C "$tmp" --strip-components=2 \
  irb-09ba7202c49b81dc7ebe774a7b7e50bf3950a162/lib/irb.rb \
  irb-09ba7202c49b81dc7ebe774a7b7e50bf3950a162/lib/irb
cp -a "$tmp/irb.rb" "$tmp/irb" stdlib/

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Mon, 26 Oct 2026 08:38:21 +0000
Subject: stdlib/irb: vendor pristine ruby/irb source

Import ruby/irb 09ba7202c49b81dc7ebe774a7b7e50bf3950a162, the
post-v1.18.0 upstream revision identified by original Opal commit
d93d3c84d8c4c8beaf3a46e7cfa4891d337c644f. The upstream license is
retained alongside this script in the integration repository.
EOF
