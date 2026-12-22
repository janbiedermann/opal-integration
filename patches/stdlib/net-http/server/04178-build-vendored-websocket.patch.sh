#!/usr/bin/env bash
set -euo pipefail
source "${PATCH_DOWNLOAD_HELPER:-$(dirname "$0")/../../../../scripts/download.sh}"

# Reproduce the historical bundle without the original unpinned npm install.
# esbuild-wasm produces the same output as the native 0.28.2 executable.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
download_verified https://registry.npmjs.org/ws/-/ws-8.22.1.tgz \
  a5cdb19c7090b816ffc109b6d928d352aa2bce73e38f73bd9678d484a62d2f75 "$tmp/ws.tgz"
download_verified https://registry.npmjs.org/esbuild-wasm/-/esbuild-wasm-0.28.2.tgz \
  61594de12ce998652be2aa0ab72dda54bfa49407fb37ee3464468a2aac306baa "$tmp/esbuild.tgz"
mkdir -p "$tmp/node_modules/ws" "$tmp/esbuild"
tar -xzf "$tmp/ws.tgz" -C "$tmp/node_modules/ws" --strip-components=1
tar -xzf "$tmp/esbuild.tgz" -C "$tmp/esbuild" --strip-components=1
(
  cd "$tmp"
  node esbuild/bin/esbuild --bundle --format=cjs --platform=node --target=node22 \
    --legal-comments=none --outfile=ws.cjs ws >&2
)
echo 'bdbf825c72d0c077bf74d43fa8d31a5634b3995a73c8d5ea9769563c2fdbe4cc  '"$tmp/ws.cjs" | sha256sum -c - >&2
out=stdlib/dependencies/ws
[[ ! -e "$out" ]] || { echo "Destination exists: $out" >&2; exit 1; }
mkdir -p "$out"
cp "$tmp/node_modules/ws/LICENSE" "$out/LICENSE"
cp "$tmp/ws.cjs" "$out/ws.cjs"
node - "$tmp/ws.cjs" "$out/ws_source.rb" <<'NODE'
const fs = require("node:fs");
const bundle = fs.readFileSync(process.argv[2], "utf8");
const lines = [
  "# Generated file - the vendored ws library (see README.md next to this",
  "# file) as a Ruby string, embedded by the exe payloads and run at",
  "# server-listen time with new Function. NEVER EDIT: regenerate with",
  "#",
  "#     node tasks/ws_vendor.mjs",
  "#",
  "module Net",
  "  module HTTP",
  "    class Server",
  "      class Backend",
  "        # ws 8.22.1 (MIT, LICENSE here), esbuild-bundled to one",
  "        # CommonJS file; only the node-reachable server layer ever runs it.",
  `        WS_SOURCE = ${JSON.stringify(bundle)}`,
  "      end",
  "    end",
  "  end",
  "end",
  "",
];
fs.writeFileSync(process.argv[3], lines.join("\n"));
NODE
echo '0e8de73cb44e601d3ffbcbd804e99779ff3ebfed63b5ca5d5a88ea96bf1f769a  '"$out/ws_source.rb" | sha256sum -c - >&2

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Sun, 1 Nov 2026 23:51:51 +0000
Subject: vendor reproducible ws 8.22.1 bundle

Reconstruct the historical generated bundle from npm ws 8.22.1 and
esbuild-wasm 0.28.2 with the original build flags. Check both resulting
files against the historical bytes; retain the upstream ws license.
EOF
