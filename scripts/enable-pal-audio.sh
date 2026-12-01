#!/bin/bash
# Enable the sm6225 (bengal) QTI audio HAL — the one that talks PAL/AGM instead of
# raw ALSA FE PCMs (bengal kernel has no FE PCM devices at all).
# Library modules (libar-pal, libagmclient, ...) are taken from the vendor blobs, so we
# only add the header modules the HAL needs. Idempotent.
set -euo pipefail
cd "$HOME/android" || exit 1

A=hardware/qcom-caf/sm6225/audio

# 0) the sm6225 soong namespace must see the vendor blob modules (libar-pal, libagm, ...)
python3 - <<'PY'
p = "hardware/qcom-caf/sm6225/Android.bp"
s = open(p).read()
if '"vendor/xiaomi/topaz"' not in s:
    s = s.replace('"vendor/qcom/opensource/display",',
                  '"vendor/qcom/opensource/display",\n        "vendor/xiaomi/topaz",', 1)
    open(p, "w").write(s)
    print("Android.bp: imported vendor/xiaomi/topaz")
else:
    print("Android.bp: vendor/xiaomi/topaz already imported")
PY

# 1) header modules whose Android.bp files are disabled (we do not want the
#    library modules defined there — blobs provide them).
#    Soong forbids export dirs with '..', so each module lives in its own directory.
rm -rf "$A/headers"
cat > "$A/pal/Android.bp" <<'EOF'
// Header-only module for the sm6225 audio HAL.
// libar-pal.so itself is shipped as a vendor blob.
cc_library_headers {
    name: "libarpal_headers",
    vendor: true,
    export_include_dirs: [
        "context_manager/inc",
        "device/inc",
        "inc",
        "ipc/HwBinders/pal_ipc_client/inc",
        "ipc/HwBinders/pal_ipc_server/inc",
        "plugins/codecs",
        "resource_manager/inc",
        "session/inc",
        "stream/inc",
        "utils/inc",
    ],
}
EOF

cat > "$A/agm/ipc/HwBinders/Android.bp" <<'EOF'
// Header-only module for the sm6225 audio HAL.
// libagmclient.so itself is shipped as a vendor blob.
cc_library_headers {
    name: "libagmclient_headers",
    vendor: true,
    export_include_dirs: [
        "agm_ipc_client/inc",
        "agm_ipc_service/inc",
    ],
}
EOF
rm -f "$A/agm/ipc/HwBinders/agm_ipc_client/Android.bp"

cat > "$A/primary-hal/hal/audio_extn/Android.bp" <<'EOF'
// Header-only module for the sm6225 audio HAL.
cc_library_headers {
    name: "libaudio_extn_headers",
    vendor: true,
    export_include_dirs: ["inc"],
}
EOF

# 2) the HAL itself + qtiaudio defaults
[ -f "$A/primary-hal/hal/Android.bp.disabled" ] && mv "$A/primary-hal/hal/Android.bp.disabled" "$A/primary-hal/hal/Android.bp"
[ -f "$A/primary-hal/Android.bp.disabled" ] && mv "$A/primary-hal/Android.bp.disabled" "$A/primary-hal/Android.bp"

# 3) the legacy ALSA HAL from sm8250 must not define audio.primary.bengal anymore
[ -f hardware/qcom-caf/sm8250/audio/hal/Android.bp ] && mv hardware/qcom-caf/sm8250/audio/hal/Android.bp hardware/qcom-caf/sm8250/audio/hal/Android.bp.disabled

echo "enabled:"
ls "$A/primary-hal/hal/Android.bp" "$A/primary-hal/Android.bp" \
   "$A/pal/Android.bp" "$A/agm/ipc/HwBinders/Android.bp" \
   "$A/primary-hal/hal/audio_extn/Android.bp"
ls hardware/qcom-caf/sm8250/audio/hal/ | head -3
