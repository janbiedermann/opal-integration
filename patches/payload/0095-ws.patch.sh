#!/usr/bin/env bash
set -euo pipefail

mkdir -p lib/opal/dependencies/node_modules
git mv lib/opal/cli_runners/node_modules/ws lib/opal/dependencies/node_modules/ws

echo 'Subject: payload: move vendored ws to dependencies'
