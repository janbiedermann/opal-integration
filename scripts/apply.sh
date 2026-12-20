#!/bin/sh
# Apply the whole patch series to an Opal checkout at the base commit.
#   ./scripts/apply.sh /path/to/opal-checkout
set -eu
patches=$(cd "$(dirname "$0")/../patches" && pwd)
target=${1:?usage: ./apply.sh <opal-checkout-dir>}
cd "$target"
find "$patches" -name '[0-9]*.patch' -printf '%f\t%p\n' | sort | cut -f2- | while IFS= read -r p; do
  echo "applying $(basename "$p")"
  git apply --index "$p"
done
echo "done; run: git submodule update --init && git write-tree"
