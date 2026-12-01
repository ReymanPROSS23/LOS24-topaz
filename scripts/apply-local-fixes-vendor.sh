#!/bin/bash
# Local fixes for the topaz vendor blob definitions (lineage-24.0 / Android 17).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HOME/android/vendor/xiaomi/topaz" || exit 1

# 1) Android 17 removed libheif; libwfdcommonutils was the only user.
if grep -q '"libheif"' Android.bp; then
  sed -i '/^ *"libheif",$/d' Android.bp
  echo "removed libheif dependency from libwfdcommonutils"
fi

# 2) libwfdservice links against audio AIDL types V4, but its transitive
#    dependency (audioclient-types-aidl-cpp) already uses V5. Soong refuses
#    modules depending on two versions of the same aidl_interface.
#    Miracast/WFD will not load at runtime (V4-cpp.so is not built in 17).
if grep -q '"android.media.audio.common.types-V4-cpp"' Android.bp; then
  sed -i '/^ *"android.media.audio.common.types-V4-cpp",$/d' Android.bp
  echo "removed android.media.audio.common.types-V4-cpp dependency from libwfdservice"
fi

# 3) LOS 24.0 builds libdisplayconfig.qti from vendor/qcom/opensource/display
#    (SOONG_CONFIG_qtidisplay).  The stock prebuilt is still referenced by other
#    vendor blobs (and gets installed as their dependency), but both would land
#    on vendor/lib64/libdisplayconfig.qti.so -> packaging conflict.
#    Keep the module for linking, make it non-installable.
python3 - <<'PY'
p = "Android.bp"
s = open(p).read()
old = '''cc_prebuilt_library_shared {
    name: "libdisplayconfig.qti",
    owner: "xiaomi",'''
new = '''cc_prebuilt_library_shared {
    name: "libdisplayconfig.qti",
    owner: "xiaomi",
    installable: false,'''
if new in s:
    print("libdisplayconfig.qti already non-installable")
elif old in s:
    open(p, "w").write(s.replace(old, new, 1))
    print("libdisplayconfig.qti -> installable: false")
else:
    print("WARNING: libdisplayconfig.qti block not found")
PY


grep -n 'libheif\|audio.common.types-V4' Android.bp || echo "vendor Android.bp: no legacy deps left"

# 4) Stock HAL prebuilts (display + audio) collide with the source-built
#    hardware/qcom-caf/sm8250 HALs that LOS 24.0 builds for bengal.
python3 $HERE/fix-prebuilt-conflicts.py || true
python3 $HERE/fix-wfd-elf-check.py || true

# 5) qseecom_sample_client is a Qualcomm QA test tool for qseecom. Its prebuilt
#    links against ion_close, which the 24.0 libion no longer exports, so Soong's
#    ELF check fails at the very end of the build. Not needed at runtime.
if grep -q '^    qseecom_sample_client \\$' topaz-vendor.mk; then
  sed -i '/^    qseecom_sample_client \\$/d' topaz-vendor.mk
  echo "dropped qseecom_sample_client from PRODUCT_PACKAGES"
fi
grep -n 'qseecom_sample_client' topaz-vendor.mk || echo "topaz-vendor.mk: no qseecom_sample_client"

grep -n 'libdisplayconfig.qti' topaz-vendor.mk || echo "topaz-vendor.mk: no prebuilt libdisplayconfig.qti"
