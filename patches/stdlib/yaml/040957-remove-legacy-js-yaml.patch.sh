#!/usr/bin/env bash
set -euo pipefail

# The adapter now requires the generated js-yaml 5 distribution.
old=stdlib/js-yaml-3-6-1.js
[[ -f $old && ! -L $old ]] || { echo "Expected regular file: $old" >&2; exit 1; }
echo "93bd84cfb26fa5cfc0e329bedef652df46b60b0131c34da3f7d5f14e2b9d08d7  $old" | sha256sum -c - >&2
rm "$old"
git add -u -- "$old"

cat <<'EOF'
From: Opal Contributor <contributor@opal.example>
Date: Sat, 31 Oct 2026 16:44:44 +0000
Subject: payload: remove the replaced legacy js-yaml bundle
EOF
