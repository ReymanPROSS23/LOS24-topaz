#!/bin/bash
# Upstream 23.2 inconsistency: PalDefs.h defines PAL_STREAM_LOOPBACK_FM/HFP_RX/HFP_TX/KARAOKE/PCM
# and PAL_STREAM_PROXY_TX_WFD/TELEPHONY_RX as enums, but usecaseIdLUT lacks them, while
# usecaseKvManager.xml uses them. getStreamType() -> map::at throws and pal_init fails.
# Also drop the temporary CallStack debug (the vendor header is unavailable).
set -euo pipefail
cd "$HOME/android" || exit 1

python3 - <<'PY'
p = "hardware/qcom-caf/sm6225/audio/pal/inc/PalDefs.h"
s = open(p).read()
anchor = '    {std::string{ "PAL_STREAM_SENSOR_PCM_DATA" },          PAL_STREAM_SENSOR_PCM_DATA},\n'
extra = (
    '    {std::string{ "PAL_STREAM_LOOPBACK_PCM" },            PAL_STREAM_LOOPBACK_PCM},\n'
    '    {std::string{ "PAL_STREAM_LOOPBACK_HFP_RX" },         PAL_STREAM_LOOPBACK_HFP_RX},\n'
    '    {std::string{ "PAL_STREAM_LOOPBACK_HFP_TX" },         PAL_STREAM_LOOPBACK_HFP_TX},\n'
    '    {std::string{ "PAL_STREAM_LOOPBACK_FM" },             PAL_STREAM_LOOPBACK_FM},\n'
    '    {std::string{ "PAL_STREAM_LOOPBACK_KARAOKE" },        PAL_STREAM_LOOPBACK_KARAOKE},\n'
    '    {std::string{ "PAL_STREAM_PROXY_TX_WFD" },            PAL_STREAM_PROXY_TX_WFD},\n'
    '    {std::string{ "PAL_STREAM_PROXY_TX_TELEPHONY_RX" },   PAL_STREAM_PROXY_TX_TELEPHONY_RX},\n'
)
if "PAL_STREAM_PROXY_TX_TELEPHONY_RX\" }" in s:
    print("LUT already patched")
elif anchor in s:
    open(p, "w").write(s.replace(anchor, anchor + extra, 1))
    print("added 7 stream types to usecaseIdLUT")
else:
    raise SystemExit("anchor not found in PalDefs.h")

p2 = "hardware/qcom-caf/sm6225/audio/pal/Pal.cpp"
s2 = open(p2).read()
s2 = s2.replace('#include <mutex>\n#include <utils/CallStack.h>', '#include <mutex>', 1)
s2 = s2.replace('\n        android::CallStack::logStack("pal_init_throw", nullptr, ANDROID_LOG_ERROR);', '', 1)
open(p2, "w").write(s2)
print("removed temporary CallStack debug")
PY
grep -c 'PAL_STREAM_PROXY_TX_TELEPHONY_RX' hardware/qcom-caf/sm6225/audio/pal/inc/PalDefs.h
grep -c 'CallStack' hardware/qcom-caf/sm6225/audio/pal/Pal.cpp || true
