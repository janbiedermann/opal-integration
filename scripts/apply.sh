#!/bin/sh
# Apply the whole patch series to an Opal checkout at the base commit.
#   ./scripts/apply.sh /path/to/opal-checkout
set -eu
patches=$(cd "$(dirname "$0")/../patches" && pwd)
target=${1:?usage: ./scripts/apply.sh <opal-checkout-dir>}
cd "$target"
# In byte order, '-' precedes digits, so 0001- sorts before 00012-.
find "$patches" -name '[0-9]*.patch' -printf '%f\t%p\n' | LC_ALL=C sort | cut -f2- | while IFS= read -r p; do
  echo "applying $(basename "$p")"
  git apply --index "$p"
done
echo "done; run: git submodule update --init && git write-tree"
