#!/usr/bin/env python3
"""Remove PRODUCT_PACKAGES entries that no longer exist in LineageOS 24.0.

- libsndcardparser: provided by the 23.2 CAF AGM (hardware/qcom-caf/sm6225|sm8450),
  but LOS 24.0 bengal builds audio from hardware/qcom-caf/sm8250, which has no
  such module.
- IPACM_Filter_cfg.xml: only in data-ipa-cfg-mgr CAF variants; LOS 24.0 uses
  vendor/qcom/opensource/data-ipa-cfg-mgr-legacy-um, which ships only IPACM_cfg.xml.
"""
import re

PATH = "device/xiaomi/topaz/device.mk"
remove = ["libsndcardparser", "IPACM_Filter_cfg.xml"]

lines = open(PATH).read().split("\n")
changed = []

i = 0
while i < len(lines):
    line = lines[i]
    m = re.match(r'^\s*([A-Za-z0-9_.@-]+)\s*(\\?)\s*$', line)
    if m and m.group(1) in remove and line.startswith(" "):
        name, cont = m.group(1), m.group(2)
        if cont:
            # mid-list: just drop the line
            del lines[i]
        else:
            # last element: drop it and the continuation on the previous element
            del lines[i]
            j = i - 1
            while j >= 0 and lines[j].strip() == "":
                j -= 1
            if j >= 0 and lines[j].rstrip().endswith("\\"):
                lines[j] = lines[j].rstrip()[:-1].rstrip()
        changed.append(name)
        continue
    i += 1

if changed:
    open(PATH, "w").write("\n".join(lines))
    print("removed: %s" % ", ".join(changed))
else:
    print("nothing to remove")
