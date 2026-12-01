#!/bin/bash
# The prebuilt kernel headers of bengal put the display UAPI in display/,
# while LineageOS 24.0 display HAL (hardware/qcom-caf/sm8250) includes them as
# <drm/msm_drm_pp.h>, <drm/sde_drm.h>, <media/msm_sde_rotator.h>.
# Extend headers_install so these land on the usual UAPI paths.
set -euo pipefail
MK="$HOME/android/device/xiaomi/topaz-kernel/kernel-headers/Makefile"
[ -f "$MK" ] || { echo "kernel-headers Makefile not found"; exit 1; }

if ! grep -q 'display/drm' "$MK"; then
  python3 - "$MK" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
old = "\t@rsync -mrq $(shell pwd)/* $(O)/usr/include\n"
new = ("\t@rsync -mrq $(shell pwd)/* $(O)/usr/include\n"
       "\t@mkdir -p $(O)/usr/include/drm $(O)/usr/include/media\n"
       "\t@if [ -d $(shell pwd)/display/drm ]; then rsync -m $(shell pwd)/display/drm/* $(O)/usr/include/drm/; fi\n"
       "\t@if [ -d $(shell pwd)/display/media ]; then rsync -m $(shell pwd)/display/media/* $(O)/usr/include/media/; fi\n")
assert old in s, "rsync line not found"
open(p, "w").write(s.replace(old, new, 1))
print("kernel-headers Makefile: display UAPI exposed")
PY
else
  echo "kernel-headers Makefile already patched"
fi
sed -n '1,12p' "$MK"
