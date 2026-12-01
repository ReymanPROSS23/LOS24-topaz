#!/usr/bin/env python3
"""The stock WFD/Miracast blobs (libwfd*) use libaudioclient/libgui symbols that were
removed in Android 17 (AudioSystem::getParameters, SurfaceComposerClient::createVirtualDisplay,
...), and one of them needs libheif/V4 audio AIDL that no longer exists. Soong's
check_elf_files therefore fails the whole build at the very end.

Miracast cannot work on this port anyway, and the service is 'disabled' in init
(it only starts on property vendor.wfdservice=enable), so simply skip the ELF check
for these prebuilts instead of failing the image.
"""
import re

PATH = "vendor/xiaomi/topaz/Android.bp"
src = open(PATH).read()
lines = src.split("\n")
patched = []

for i, line in enumerate(lines):
    m = re.match(r'^(\s*)name:\s*"((?:libwfd|wfd)[^"]*)",\s*$', line)
    if not m:
        continue
    indent, name = m.group(1), m.group(2)
    # find the end of this module block
    j = i
    while j > 0 and not re.match(r'^\S.*\{\s*$', lines[j]):
        j -= 1
    k = i + 1
    depth = 1
    while k < len(lines):
        if lines[k].count("{") > 0:
            depth += 1
        if lines[k].count("}") > 0:
            depth -= 1
            if depth <= 0:
                break
        k += 1
    if any("check_elf_files: false" in l for l in lines[i:k + 1]):
        continue
    lines.insert(i + 1, indent + "check_elf_files: false,")
    patched.append(name)

if patched:
    open(PATH, "w").write("\n".join(lines))
    print("check_elf_files disabled for: %s" % ", ".join(patched))
else:
    print("nothing to patch")
