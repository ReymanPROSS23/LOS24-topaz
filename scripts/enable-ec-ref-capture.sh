#!/bin/bash
# usecaseKvManager.xml uses PAL_DEVICE_IN_ECHO_REF, but deviceIdLUT only contains it when
# EC_REF_CAPTURE_ENABLED is defined (AUDIO_FEATURE_ENABLED_EC_REF_CAPTURE=true).
set -euo pipefail
cd "$HOME/android" || exit 1
F=device/xiaomi/topaz/BoardConfig.mk
if grep -q 'AUDIO_FEATURE_ENABLED_EC_REF_CAPTURE' "$F"; then
  echo "already set"
else
  python3 - <<'PY'
p = "device/xiaomi/topaz/BoardConfig.mk"
s = open(p).read()
anchor = "AUDIO_FEATURE_ENABLED_DLKM := true\n"
if anchor not in s:
    raise SystemExit("anchor not found")
s = s.replace(anchor, anchor + "AUDIO_FEATURE_ENABLED_EC_REF_CAPTURE := true\n", 1)
open(p, "w").write(s)
print("enabled AUDIO_FEATURE_ENABLED_EC_REF_CAPTURE")
PY
fi
grep -n 'EC_REF_CAPTURE' "$F"
