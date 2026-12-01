#!/bin/bash
# android.hardware.soundtrigger@2.3::ISoundTriggerHw/default is declared by the device manifest
# and, after restoring the upstream audio HAL bp, also by manifest_non_qmaa.xml -> VINTF conflict.
set -euo pipefail
cd "$HOME/android" || exit 1
python3 - <<'PY'
p = "hardware/qcom-caf/sm6225/audio/primary-hal/configs/common/manifest_non_qmaa.xml"
s = open(p).read()
block = """    <hal format="hidl">
        <name>android.hardware.soundtrigger</name>
        <transport>hwbinder</transport>
        <version>2.3</version>
        <interface>
            <name>ISoundTriggerHw</name>
            <instance>default</instance>
        </interface>
    </hal>
"""
if block in s:
    open(p, "w").write(s.replace(block, "", 1))
    print("removed soundtrigger from manifest_non_qmaa.xml")
elif "soundtrigger" not in s:
    print("already removed")
else:
    print("WARNING: block not matched")
PY
grep -c soundtrigger hardware/qcom-caf/sm6225/audio/primary-hal/configs/common/manifest_non_qmaa.xml || true
