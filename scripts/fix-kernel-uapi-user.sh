#!/bin/bash
# The Xiaomi bengal UAPI dump still contains kernel-internal annotations (__user),
# which userspace cannot parse: "expected ';' at end of declaration list" and then
# "no member named 'buffer'". Strip them from the exported sound headers.
set -euo pipefail
HDR="$HOME/android/device/xiaomi/topaz-kernel/kernel-headers"
cd "$HDR" || exit 1

count=0
for f in sound/*.h; do
  [ -f "$f" ] || continue
  if grep -q '__user' "$f"; then
    sed -i 's/__user[[:space:]]*//g' "$f"
    echo "stripped __user: $f"
    count=$((count+1))
  fi
done
echo "files changed: $count"
if [ "$count" -gt 0 ]; then
  touch "$HDR/Makefile"
fi
