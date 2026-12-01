#!/usr/bin/env python3
"""Android 17 (BOARD_API_LEVEL >= 202604) rejects vendor seapp_contexts entries that
label platform-signed apps: PowerOffAlarm.apk is installed to system_ext, so the CAF
rule putting it into vendor_poweroffalarm_app is a Treble labeling violation.

The app is a Xiaomi "alarm while powered off" helper; without the vendor domain it runs
as a normal platform_app. Keeping it on system_ext (it uses platform APIs) is the safer
choice than moving it to /vendor.
"""
PATH = "device/qcom/sepolicy_vndr/generic/vendor/common/seapp_contexts"
BAD = "name=com.qualcomm.qti.poweroffalarm"

lines = open(PATH).read().split("\n")
out = [l for l in lines if BAD not in l]
removed = len(lines) - len(out)
if removed:
    open(PATH, "w").write("\n".join(out))
    print("removed %d poweroffalarm seapp_contexts rule(s)" % removed)
else:
    print("nothing to remove")
