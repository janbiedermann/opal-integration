#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# ruby/prism v2.1.0, commit ca15cb3d8b30144b8589e053db24c9be5a204fcf
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/ruby/prism/tar.gz/ca15cb3d8b30144b8589e053db24c9be5a204fcf \
  57e7d649edc275baa846f749b31001ba11ac644b6ce70a44845972196409fd9c "$tmp/prism.tgz"
tar -xzf "$tmp/prism.tgz" -C "$tmp"
src="$tmp/prism-ca15cb3d8b30144b8589e053db24c9be5a204fcf"
test "$(git hash-object lib/opal/parser/prism-1.9.0.config.yml)" = 4e5b077a351ff1937e7d96ccc1cb5410d280e876
test "$(git hash-object lib/opal/parser/prism-1.9.0-LICENSE.md)" = 2d449f909f21778746fa1e6bfc32bd2254d78830
rm lib/opal/parser/prism-1.9.0.config.yml lib/opal/parser/prism-1.9.0-LICENSE.md
install -m 644 "$src/config.yml" lib/opal/parser/prism-2.1.0.config.yml
install -m 644 "$src/LICENSE.md" lib/opal/parser/prism-2.1.0-LICENSE.md
echo 'Subject: parser: import Prism 2.1.0 generator inputs'
