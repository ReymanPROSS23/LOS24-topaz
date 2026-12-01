#!/bin/bash
# PAL (blob libar-pal.so) talks to AGM through libagmclient.so (HIDL client), so the
# vendor.qti.hardware.AGMIPC@1.0-service must be running. It is not part of the build yet:
# the agm_ipc_service Android.bp is disabled and the -impl module comes from Android-15 blobs.
# Build the HIDL wrapper + service from the sm6225 agm sources and start the service.
set -euo pipefail
cd "$HOME/android" || exit 1

A=hardware/qcom-caf/sm6225/audio

# 1) HIDL interface for AGMIPC (subdirs include) + the service/impl
[ -f "$A/agm/ipc/HwBinders/interfaces/Android.bp.disabled" ] && mv "$A/agm/ipc/HwBinders/interfaces/Android.bp.disabled" "$A/agm/ipc/HwBinders/interfaces/Android.bp"
[ -f "$A/agm/ipc/HwBinders/agm_ipc_service/Android.bp.disabled" ] && mv "$A/agm/ipc/HwBinders/agm_ipc_service/Android.bp.disabled" "$A/agm/ipc/HwBinders/agm_ipc_service/Android.bp"

# 2) the blob -impl module must not clash with the source-built one
python3 - <<'PY'
p = "vendor/xiaomi/topaz/Android.bp"
s = open(p).read()
old = '    name: "vendor.qti.hardware.AGMIPC@1.0-impl",'
new = '    name: "vendor.qti.hardware.AGMIPC@1.0-impl-blob",'
if new in s:
    print("blob impl already renamed")
elif old in s:
    s = s.replace(old, new, 1)
    # make sure it is not installed under the old name
    open(p, "w").write(s)
    print("renamed blob AGMIPC impl module")
else:
    print("WARNING: blob AGMIPC impl module not found")
PY

# 3) ship the service
F=device/xiaomi/topaz/device.mk
if grep -q 'vendor.qti.hardware.AGMIPC@1.0-service' "$F"; then
  echo "device.mk already ships AGMIPC service"
else
  python3 - <<'PY'
p = "device/xiaomi/topaz/device.mk"
s = open(p).read()
anchor = "PRODUCT_PACKAGES += \\\n    android.hardware.audio.effect@7.0-impl \\\n"
add = ("PRODUCT_PACKAGES += \\\n"
       "    vendor.qti.hardware.AGMIPC@1.0-service \\\n"
       "    vendor.qti.hardware.AGMIPC@1.0-service.rc\n\n")
if anchor not in s:
    raise SystemExit("anchor not found in device.mk")
s = s.replace(anchor, add + anchor, 1)
open(p, "w").write(s)
print("device.mk: added AGMIPC service")
PY
fi
grep -n 'AGMIPC' "$F" | head -4
