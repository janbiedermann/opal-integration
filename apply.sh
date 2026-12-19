#!/bin/sh
# Apply the whole patch series to an Opal checkout at the base commit.
#   ./apply.sh /path/to/opal-checkout
set -eu
here=$(cd "$(dirname "$0")" && pwd)
target=${1:?usage: ./apply.sh <opal-checkout-dir>}
cd "$target"
find "$here" -name '[0-9]*.patch' -printf '%f\t%p\n' | sort | cut -f2- | while IFS= read -r p; do
  echo "applying $(basename "$p")"
  git apply --index "$p"
done
echo "done; run: git submodule update --init && git write-tree"
