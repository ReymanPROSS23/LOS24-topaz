#!/bin/bash
# Bake the empty keylayout for the Goodix gesture input device (uinput-goodix) into the image.
set -euo pipefail
cd "$HOME/android" || exit 1
mkdir -p device/xiaomi/topaz/configs/keylayout
cp -f $HERE/keylayout/uinput-goodix.kl device/xiaomi/topaz/configs/keylayout/uinput-goodix.kl

F=device/xiaomi/topaz/device.mk
if grep -q 'uinput-goodix.kl' "$F"; then
  echo "device.mk already has the keylayout"
else
  python3 - <<'PY'
p = "device/xiaomi/topaz/device.mk"
s = open(p).read()
anchor = "PRODUCT_COPY_FILES += \\\n"
add = ("PRODUCT_COPY_FILES += \\\n"
       "    $(LOCAL_PATH)/configs/keylayout/uinput-goodix.kl:"
       "$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/uinput-goodix.kl\n\n")
if anchor not in s:
    raise SystemExit("anchor not found")
open(p, "w").write(s.replace(anchor, add + anchor, 1))
print("device.mk: added uinput-goodix keylayout")
PY
fi
grep -n 'uinput-goodix' "$F" | head -3
