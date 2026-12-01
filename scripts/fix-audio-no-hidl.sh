#!/bin/bash
# The sm6225 HAL builds, but crashes in AudioExtn::audio_extn_hidl_init():
#   sp<IPAL> service = new PAL();   -> SIGSEGV, because PAL/AGM HIDL "-impl" classes come
# from Android-15 vendor blobs whose C++ ABI does not match Android 17 headers.
# libar-pal.so already exports the plain C API (pal_init/pal_stream_open), so build the HAL
# without the PAL/AGM HIDL wrappers and talk to PAL in-process.
set -euo pipefail
cd "$HOME/android" || exit 1
F=device/xiaomi/topaz/BoardConfig.mk
python3 - <<'PY'
p = "device/xiaomi/topaz/BoardConfig.mk"
s = open(p).read()
s = s.replace("AUDIO_FEATURE_ENABLED_PAL_HIDL := true", "AUDIO_FEATURE_ENABLED_PAL_HIDL := false")
s = s.replace("AUDIO_FEATURE_ENABLED_AGM_HIDL := true", "AUDIO_FEATURE_ENABLED_AGM_HIDL := false")
open(p, "w").write(s)
print("patched", p)
PY
grep -n 'AUDIO_FEATURE_ENABLED_PAL_HIDL\|AUDIO_FEATURE_ENABLED_AGM_HIDL' "$F"
