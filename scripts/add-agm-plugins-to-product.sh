#!/bin/bash
# card-defs.xml loads libagm_mixer_plugin.so for the virtual card, but nothing pulled it into
# the image after the blob module was renamed. Ship the source-built AGM tinyalsa plugins.
set -euo pipefail
cd "$HOME/android" || exit 1
F=device/xiaomi/topaz/device.mk
if grep -q 'libagm_mixer_plugin' "$F"; then
  echo "already present"
else
  python3 - <<'PY'
p = "device/xiaomi/topaz/device.mk"
s = open(p).read()
anchor = "PRODUCT_PACKAGES += \\\n    vendor.qti.hardware.AGMIPC@1.0-service \\\n"
add = ("PRODUCT_PACKAGES += \\\n"
       "    libagm_pcm_plugin \\\n"
       "    libagm_mixer_plugin \\\n"
       "    libagm_compress_plugin\n\n")
if anchor not in s:
    raise SystemExit("anchor not found")
s = s.replace(anchor, add + anchor, 1)
open(p, "w").write(s)
print("added AGM tinyalsa plugins")
PY
fi
grep -n 'libagm_.*plugin' "$F" | head -5
