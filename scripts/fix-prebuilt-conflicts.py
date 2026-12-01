#!/usr/bin/env python3
"""Mark stock vendor prebuilts as non-installable when LOS 24.0 builds the same
library from source (hardware/qcom-caf/sm8250/{display,audio}), otherwise Soong
reports a packaging conflict on the same vendor/lib64 path.

Usage: fix-prebuilt-conflicts.py [name ...]
"""
import re
import sys

PATH = "Android.bp"
targets = sys.argv[1:] or [
    "libdisplaydebug",
    "libhistogram",
    "libqdutils",
    "libsdmcore",
    "libsdmutils",
    "libsdedrm",
    "audio.primary.bengal",
    "vendor.qti.hardware.display.composer-service",
]

src = open(PATH).read()
lines = src.split("\n")
changed = []

for target in targets:
    for i, line in enumerate(lines):
        m = re.match(r'^(\s*)name:\s*"%s",\s*$' % re.escape(target), line)
        if not m:
            continue
        indent = m.group(1)
        # walk back to the module block header
        j = i
        while j > 0 and not re.match(r'^\s*(cc_prebuilt_\w+|cc_library\w*|android_app|phony)\s*\{\s*$', lines[j]):
            j -= 1
        header = lines[j].strip()
        if "prebuilt" not in header:
            continue
        # already patched?
        k = i + 1
        while k < len(lines) and not re.match(r'^\s*\},?\s*$', lines[k]) and not re.match(r'^\s*name:', lines[k]):
            if "installable: false" in lines[k]:
                break
            k += 1
        if any("installable: false" in l for l in lines[i:k + 1]):
            print("already non-installable: %s" % target)
            continue
        lines.insert(i + 1, indent + "installable: false,")
        changed.append(target)
        break

if changed:
    open(PATH, "w").write("\n".join(lines))
    print("non-installable: %s" % ", ".join(changed))
else:
    print("nothing to change")
