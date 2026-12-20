#!/usr/bin/env bash
set -euo pipefail

git rm -q -- lib/opal/cli_runners/node_modules/.package-lock.json

echo 'Subject: payload: remove obsolete dependency lockfile'
