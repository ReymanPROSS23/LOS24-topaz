#!/usr/bin/env python3
"""Resolve duplicate module names between the bengal display tree (sm6225) and the 24.0
qcom display trees.

Both namespaces are in the build: vendor blobs (which import sm6225) and the 24.0
display code (which imports vendor/qcom/opensource/display). Where a module name exists in
both, keep the sm6225 one non-installable so exactly one library ships - the 24.0 one from
vendor/qcom/opensource/{display,commonsys-intf/display}.
"""
import os
import re
import sys

SM6225 = "hardware/qcom-caf/sm6225/display"
VENDOR_TREES = ["vendor/qcom/opensource/display", "vendor/qcom/opensource/commonsys-intf/display",
                "vendor/qcom/opensource/commonsys/display"]


def module_names(tree):
    names = set()
    for dirpath, _d, files in os.walk(tree):
        for f in files:
            if f != "Android.bp":
                continue
            try:
                s = open(os.path.join(dirpath, f), errors="ignore").read()
            except OSError:
                continue
            for m in re.finditer(r'^\s*name:\s*"([^"]+)",\s*$', s, re.M):
                names.add(m.group(1))
    return names


sm = module_names(SM6225)
other = set()
for t in VENDOR_TREES:
    if os.path.isdir(t):
        other |= module_names(t)

dups = sorted(sm & other)
print("duplicates:", ", ".join(dups) if dups else "(none)")

patched = []
for dirpath, _d, files in os.walk(SM6225):
    for f in files:
        if f != "Android.bp":
            continue
        p = os.path.join(dirpath, f)
        s = open(p, errors="ignore").read()
        new = s
        for name in dups:
            pat = re.compile(r'^(cc_library_shared\s*\{\s*\n\s*name: "%s",\s*\n)' % re.escape(name), re.M)
            if pat.search(new) and ("installable: false" not in new):
                new = pat.sub(r'\1    installable: false,\n', new, count=1)
                patched.append(name)
        if new != s:
            open(p, "w").write(new)

print("marked non-installable:", ", ".join(patched) if patched else "(none)")
