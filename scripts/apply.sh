#!/usr/bin/env bash
# Apply the whole patch series to an Opal checkout at the base commit.
#   ./scripts/apply.sh /path/to/opal-checkout
set -euo pipefail
patches=$(cd "$(dirname "$0")/../patches" && pwd)
target=${1:?usage: ./scripts/apply.sh <opal-checkout-dir>}
cd "$target"
# Build the entire mailbox before starting git am, so a read error cannot
# commit a partial series. Keep the original patch files untouched.
mailbox=$(mktemp)
trap 'rm -f "$mailbox"' EXIT

# In byte order, '-' precedes digits, so 0001- sorts before 00012-.
find "$patches" -name '[0-9]*.patch' -printf '%f\t%p\n' | LC_ALL=C sort |
while IFS=$'\t' read -r name path; do
  printf 'From %040d Mon Sep 17 00:00:00 2001\n' 0
  LC_ALL=C awk -v name="$name" '
    NR == 1 && /^From / { next }
    !body && /^#/ { next }
    !body && /^Author: / { sub(/^Author:/, "From:") }
    !body && /^From: / { author = 1 }
    !body && /^Subject: / { subject = 1 }
    !body && (/^$/ || /^diff --git /) {
      if (!author) print "From: unknown <unkn@wn.local>"
      if (!subject) print "Subject: " name
      if (NF) print ""
      body = 1
    }
    { print }
  ' "$path"
  printf '\n'
done > "$mailbox"

git am --keep-cr "$mailbox"
echo "done; run: git submodule update --init && git write-tree"
