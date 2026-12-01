#!/bin/bash
# The QTI power HAL binary had no file_contexts entry, so init could not give it a domain
# and the service never started (system_server then waits forever for
# android.hardware.power.IPower/default and boot never completes).
set -euo pipefail
cd "$HOME/android" || exit 1
F=device/xiaomi/topaz/sepolicy/vendor/file_contexts
if grep -q 'power-service-qti' "$F"; then
  echo "already present"
else
  cat >> "$F" <<'EOF'

# Power (QTI AIDL power HAL)
/(vendor|system/vendor)/bin/hw/android\.hardware\.power-service-qti u:object_r:hal_power_default_exec:s0
EOF
  echo "added power-service-qti label"
fi
tail -4 "$F"
