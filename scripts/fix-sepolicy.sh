#!/bin/bash
# Fix the sm6225 sepolicy layout for the LINEAGE-24.0 build.
#
# The xiaomi-topaz-dev fork of android_device_qcom_sepolicy_vndr is checked out at
# device/qcom/sepolicy_vndr (23.2 layout) and its SEPolicy.mk points at
# device/qcom/sepolicy_vndr/sm6225, which does not exist in the repo.  The policy
# itself lives directly in the repo root (generic/vendor, qva/vendor/bengal).
# Point SEPOLICY_PATH at the repo root and skip platform dirs that are absent.
set -euo pipefail
F="$HOME/android/device/qcom/sepolicy_vndr/SEPolicy.mk"
[ -f "$F" ] || { echo "SEPolicy.mk not found"; exit 1; }

if grep -q 'device/qcom/sepolicy_vndr/sm6225' "$F"; then
  sed -i 's#^SEPOLICY_PATH:= device/qcom/sepolicy_vndr/sm6225$#SEPOLICY_PATH:= device/qcom/sepolicy_vndr#' "$F"
  echo "SEPOLICY_PATH -> device/qcom/sepolicy_vndr"
fi

python3 - "$F" <<'PY'
import sys, re
p = sys.argv[1]
s = open(p).read()
old = """    ifeq ($(TARGET_SEPOLICY_DIR),)
      BOARD_VENDOR_SEPOLICY_DIRS += $(SEPOLICY_PATH)/generic/vendor/$(TARGET_BOARD_PLATFORM)
      BOARD_VENDOR_SEPOLICY_DIRS += $(SEPOLICY_PATH)/qva/vendor/$(TARGET_BOARD_PLATFORM)
    else
      BOARD_VENDOR_SEPOLICY_DIRS += $(SEPOLICY_PATH)/generic/vendor/$(TARGET_SEPOLICY_DIR)
      BOARD_VENDOR_SEPOLICY_DIRS += $(SEPOLICY_PATH)/qva/vendor/$(TARGET_SEPOLICY_DIR)
    endif"""
new = """    ifeq ($(TARGET_SEPOLICY_DIR),)
      ifneq (,$(wildcard $(SEPOLICY_PATH)/generic/vendor/$(TARGET_BOARD_PLATFORM)))
        BOARD_VENDOR_SEPOLICY_DIRS += $(SEPOLICY_PATH)/generic/vendor/$(TARGET_BOARD_PLATFORM)
      endif
      ifneq (,$(wildcard $(SEPOLICY_PATH)/qva/vendor/$(TARGET_BOARD_PLATFORM)))
        BOARD_VENDOR_SEPOLICY_DIRS += $(SEPOLICY_PATH)/qva/vendor/$(TARGET_BOARD_PLATFORM)
      endif
    else
      ifneq (,$(wildcard $(SEPOLICY_PATH)/generic/vendor/$(TARGET_SEPOLICY_DIR)))
        BOARD_VENDOR_SEPOLICY_DIRS += $(SEPOLICY_PATH)/generic/vendor/$(TARGET_SEPOLICY_DIR)
      endif
      ifneq (,$(wildcard $(SEPOLICY_PATH)/qva/vendor/$(TARGET_SEPOLICY_DIR)))
        BOARD_VENDOR_SEPOLICY_DIRS += $(SEPOLICY_PATH)/qva/vendor/$(TARGET_SEPOLICY_DIR)
      endif
    endif"""
if old in s:
    open(p,'w').write(s.replace(old,new))
    print("platform sepolicy dirs -> wildcard")
elif new in s:
    print("platform sepolicy dirs already patched")
else:
    print("WARNING: pattern not found, left as is")
PY

grep -n "SEPOLICY_PATH\|wildcard" "$F" | head -20

# keys.conf files in the CAF policy hardcode the sm6225/-prefixed layout; our repo
# lives directly at device/qcom/sepolicy_vndr (same reason as SEPOLICY_PATH above).
VNDR="$HOME/android/device/qcom/sepolicy_vndr"
fixed=0
while IFS= read -r kc; do
  if grep -q 'device/qcom/sepolicy_vndr/sm6225/' "$kc"; then
    sed -i 's#device/qcom/sepolicy_vndr/sm6225/#device/qcom/sepolicy_vndr/#g' "$kc"
    echo "fixed keys.conf path: ${kc#$VNDR/}"
    fixed=$((fixed+1))
  fi
done < <(find "$VNDR" -name keys.conf)
echo "keys.conf files fixed: $fixed"
