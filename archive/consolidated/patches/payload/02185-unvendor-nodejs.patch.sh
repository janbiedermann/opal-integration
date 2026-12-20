#!/usr/bin/env bash
set -euo pipefail

git rm -qr -- stdlib/nodejs/node_modules stdlib/nodejs/js-yaml-3-6-1.js

echo 'Subject: payload: remove obsolete Node.js vendored dependencies'
