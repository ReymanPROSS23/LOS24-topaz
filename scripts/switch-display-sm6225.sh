#!/bin/bash
# Switch the display HAL for topaz from the sm8250 CAF tree (legacy ION only, incompatible
# with the bengal 5.15 kernel that exposes only dma-buf heaps) to the bengal sm6225 23.2 CAF
# tree, whose gralloc supports both allocators and can be switched with
# vendor.gralloc.use_dma_buf_heaps=1.
set -euo pipefail
cd "$HOME/android" || exit 1

# 1) hide the sm8250 display tree so its modules leave the namespace
if [ -d hardware/qcom-caf/sm8250/display ] && [ ! -d hardware/qcom-caf/sm8250/display.disabled ]; then
  mv hardware/qcom-caf/sm8250/display hardware/qcom-caf/sm8250/display.disabled
  echo "moved sm8250/display aside"
fi

# 2) make sure the sm6225 namespace is in PRODUCT_SOONG_NAMESPACES
if ! grep -q 'hardware/qcom-caf/sm6225' device/xiaomi/topaz/device.mk; then
  python3 - <<'PY'
p = "device/xiaomi/topaz/device.mk"
s = open(p).read()
anchor = "PRODUCT_SOONG_NAMESPACES += \\\n    $(LOCAL_PATH) \\\n    hardware/xiaomi"
add = "PRODUCT_SOONG_NAMESPACES += \\\n    hardware/qcom-caf/sm6225\n\n" + anchor
if anchor in s:
    s = s.replace(anchor, add, 1)
else:
    s += "\nPRODUCT_SOONG_NAMESPACES += hardware/qcom-caf/sm6225\n"
open(p, "w").write(s)
print("added sm6225 namespace to device.mk")
PY
fi

# 3) missing header lib used by the 23.2 sm6225 gralloc
if ! grep -q 'name: "device_kernel_headers"' hardware/qcom-caf/sm6225/Android.bp; then
  cat >> hardware/qcom-caf/sm6225/Android.bp <<'EOF'

cc_library_headers {
    name: "device_kernel_headers",
    defaults: ["generated_kernel_header_defaults"],
    vendor_available: true,
}
EOF
  echo "added device_kernel_headers"
fi

# 4) gralloc must use dma-buf heaps (no /dev/ion in the bengal 5.15 kernel)
if ! grep -q 'vendor.gralloc.use_dma_buf_heaps' device/xiaomi/topaz/props/vendor.prop; then
  printf '\n# bengal 5.15 has no /dev/ion, only dma-buf heaps\nvendor.gralloc.use_dma_buf_heaps=1\n' >> device/xiaomi/topaz/props/vendor.prop
  echo "added vendor.gralloc.use_dma_buf_heaps=1"
fi

echo "== state =="
grep -n 'sm6225' device/xiaomi/topaz/device.mk | head -3
tail -4 device/xiaomi/topaz/props/vendor.prop
