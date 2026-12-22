#!/usr/bin/env bash
set -euo pipefail

out=stdlib/dependencies/ws
echo 'bdbf825c72d0c077bf74d43fa8d31a5634b3995a73c8d5ea9769563c2fdbe4cc  '"$out/ws.cjs" | sha256sum -c - >&2
echo '0e8de73cb44e601d3ffbcbd804e99779ff3ebfed63b5ca5d5a88ea96bf1f769a  '"$out/ws_source.rb" | sha256sum -c - >&2
rm "$out/ws.cjs" "$out/ws_source.rb"
echo 'Subject: remove verified historical ws bundle'
