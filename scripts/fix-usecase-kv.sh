#!/bin/bash
# PAL is compiled against pal/acdbdata/kvh2xml.h; usecaseKvManager.xml must come from the same
# tree (pal/configs/bengal), otherwise PayloadBuilder fails with "map::at: key not found".
set -euo pipefail
cd "$HOME/android" || exit 1
python3 - <<'PY'
p = "device/xiaomi/topaz/device.mk"
s = open(p).read()
old = "$(LOCAL_PATH)/configs/audio/usecaseKvManager.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usecaseKvManager.xml"
new = "hardware/qcom-caf/sm6225/audio/pal/configs/bengal/usecaseKvManager.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usecaseKvManager.xml"
if new in s:
    print("already using PAL usecaseKvManager.xml")
elif old in s:
    open(p, "w").write(s.replace(old, new, 1))
    print("switched to PAL usecaseKvManager.xml")
else:
    print("WARNING: line not found")
PY
grep -n 'usecaseKvManager' device/xiaomi/topaz/device.mk | head -3
