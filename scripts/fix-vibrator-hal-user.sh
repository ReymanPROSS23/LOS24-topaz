#!/bin/bash
# The QTI vibrator HAL must run as the "system" user.
#
# AOSP init.rc chowns /sys/class/leds/vibrator/{activate,duration,state,brightness}
# to system:system (post-fs-data), but the service rc shipped in the vendor tree
# starts the HAL as "user root" with only CAP_BLOCK_SUSPEND. Root without
# CAP_DAC_OVERRIDE cannot write system:system 0660 nodes, so the HAL fails with
# EACCES on /sys/class/leds/vibrator/activate, silently falls back to the input
# force-feedback path and the device never vibrates (framework still reports
# "finished").
set -uo pipefail
cd "$HOME/android" || exit 1

RC=vendor/qcom/opensource/vibrator/aidl/vendor.qti.hardware.vibrator.service.rc
if [ ! -f "$RC" ]; then
    echo "vibrator service rc not found: $RC"
    exit 0
fi

python3 - "$RC" <<'EOF'
import sys
p = sys.argv[1]
s = open(p).read()
old = "    user root\n    group root input wakelock"
new = "    user system\n    group system input wakelock"
if new in s:
    print("already patched:", p)
elif old in s:
    open(p, 'w').write(s.replace(old, new))
    print("patched:", p)
else:
    print("pattern not found, nothing changed:", p)
EOF
