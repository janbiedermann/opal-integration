#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# ruby/prism v1.9.0, commit c0e37816e97e23e92524a4070e1b99a4025bc63f
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/ruby/prism/tar.gz/c0e37816e97e23e92524a4070e1b99a4025bc63f \
  1d90fcd65f78c361d8fb1f9a835611e3f48c1816471feed6764204f037f73383 "$tmp/prism.tgz"
tar -xzf "$tmp/prism.tgz" -C "$tmp"
src="$tmp/prism-c0e37816e97e23e92524a4070e1b99a4025bc63f"
install -m 644 "$src/config.yml" lib/opal/parser/prism-1.9.0.config.yml
install -m 644 "$src/LICENSE.md" lib/opal/parser/prism-1.9.0-LICENSE.md
echo 'Subject: parser: import Prism 1.9.0 generator inputs'
