#!/bin/bash
# Правки уровня устройства для topaz (LineageOS 24.0).
# Запускать ПОСЛЕ scripts/apply-all-fixes.sh. Идемпотентен.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HOME/android" || exit 1

step() { echo; echo "===== $* ====="; }

# --- display / gralloc (ядро без ION, только DMABUF heaps) ---
step "display: sm6225 + dma-buf heaps"
bash "$HERE/switch-display-sm6225.sh"
bash "$HERE/fix-sm6225-namespace.sh"
bash "$HERE/fix-gralloc-qti-both.sh"
python3 "$HERE/force-gralloc-handle-bengal.py"
python3 "$HERE/dedup-display-modules.py"

# --- power HAL ---
step "power HAL: SELinux label"
bash "$HERE/fix-power-sepolicy-label.sh"

# --- audio: HAL sm6225 поверх PAL/AGM ---
step "audio: PAL HAL + полный стек из исходников"
bash "$HERE/enable-pal-audio.sh"
bash "$HERE/fix-audio-no-hidl.sh"
bash "$HERE/enable-agm-service.sh"
python3 "$HERE/rename-blob-audio-modules.py"
bash "$HERE/add-agm-plugins-to-product.sh"
bash "$HERE/fix-usecase-kv.sh"
bash "$HERE/fix-usecase-id-lut.sh"
bash "$HERE/enable-ec-ref-capture.sh"
bash "$HERE/fix-soundtrigger-manifest.sh"

# --- audio: микшер/конфиги эталонной SM6225-платформы ---
step "audio: mixer_paths / resourcemanager"
cp -f "$HERE/audio/mixer_paths_bengal_idp.xml"     device/xiaomi/topaz/configs/audio/mixer_paths_bengal_idp.xml
cp -f "$HERE/audio/resourcemanager_bengal_idp.xml" device/xiaomi/topaz/configs/audio/resourcemanager_bengal_idp.xml

# --- отпечаток ---
step "fingerprint: keylayout для uinput-goodix"
bash "$HERE/fix-fingerprint-nav-keys.sh"

echo
echo "ГОТОВО. Дальше: source build/envsetup.sh && breakfast topaz && m bacon -j12"
