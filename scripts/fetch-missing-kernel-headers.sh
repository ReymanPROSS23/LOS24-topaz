#!/bin/bash
# The Xiaomi bengal kernel header dump does not ship include/uapi/media/msm_media_info.h,
# but the LineageOS 24.0 display HAL (gralloc) needs it. Take the generic Qualcomm
# UAPI header from the sm8250 kernel tree (same file, same ABI) and drop it into
# the prebuilt headers so headers_install exports it as usr/include/media/msm_media_info.h.
set -euo pipefail
DST="$HOME/android/device/xiaomi/topaz-kernel/kernel-headers/media/msm_media_info.h"
mkdir -p "$(dirname "$DST")"
if [ -s "$DST" ]; then
  echo "msm_media_info.h already present ($(stat -c %s "$DST") bytes)"
else
  curl -fsSL -o "$DST" \
    https://raw.githubusercontent.com/LineageOS/android_kernel_xiaomi_sm8250/lineage-23.2/include/uapi/media/msm_media_info.h
  echo "downloaded msm_media_info.h ($(stat -c %s "$DST") bytes)"
fi
grep -n '#include' "$DST" | head -5
# the kernel-headers generator tracks only Makefile/include/**, so force a regen
touch "$HOME/android/device/xiaomi/topaz-kernel/kernel-headers/Makefile"
