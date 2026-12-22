#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../scripts/download.sh}"

# ruby/prism v1.9.0, commit c0e37816e97e23e92524a4070e1b99a4025bc63f.
# The fixture and error corpora and benchmark files are identical to the
# copies historically imported with the JavaScript parser. The fixture corpus
# includes its third-party notices. The published gem supplies the two
# generated benchmark files absent from the source archive.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://codeload.github.com/ruby/prism/tar.gz/c0e37816e97e23e92524a4070e1b99a4025bc63f \
  1d90fcd65f78c361d8fb1f9a835611e3f48c1816471feed6764204f037f73383 "$tmp/prism.tgz"
tar -xzf "$tmp/prism.tgz" -C "$tmp"
src="$tmp/prism-c0e37816e97e23e92524a4070e1b99a4025bc63f"
test ! -e spec/lib/fixtures/parser
test ! -e spec/lib/fixtures/parser_errors
test ! -e benchmark/parser/corpus
mkdir -p spec/lib/fixtures/parser
cp -R "$src/test/prism/fixtures/." spec/lib/fixtures/parser/
mkdir -p spec/lib/fixtures/parser_errors benchmark/parser/corpus
cp -R "$src/test/prism/errors/." spec/lib/fixtures/parser_errors/
cp "$src/lib/prism/translation/ripper/shim.rb" benchmark/parser/corpus/s0_201b.rb
cp "$src/lib/prism/polyfill/byteindex.rb" benchmark/parser/corpus/s1_324b.rb
cp "$src/lib/prism/pack.rb" benchmark/parser/corpus/s2_pack.rb
cp "$src/lib/prism/translation/parser/lexer.rb" benchmark/parser/corpus/s3_34kb.rb
download_verified https://rubygems.org/downloads/prism-1.9.0.gem \
  7b530c6a9f92c24300014919c9dcbc055bf4cdf51ec30aed099b06cd6674ef85 "$tmp/prism.gem"
mkdir "$tmp/gem"
tar -xf "$tmp/prism.gem" -C "$tmp/gem" data.tar.gz
tar -xzf "$tmp/gem/data.tar.gz" -C "$tmp/gem" lib/prism/dispatcher.rb lib/prism/node.rb
cp "$tmp/gem/lib/prism/dispatcher.rb" benchmark/parser/corpus/s4_114kb.rb
cp "$tmp/gem/lib/prism/node.rb" benchmark/parser/corpus/s5_639kb.rb
find spec/lib/fixtures/parser spec/lib/fixtures/parser_errors benchmark/parser/corpus -type f -exec chmod 644 {} +
# The fixture corpus includes names that may match local Git exclude rules.
git add -f spec/lib/fixtures/parser spec/lib/fixtures/parser_errors benchmark/parser/corpus
echo 'Subject: parser: import Prism 1.9.0 test and benchmark fixtures'
