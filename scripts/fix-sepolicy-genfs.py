#!/usr/bin/env python3
"""Android 17 platform policy now labels sysfs /class/typec itself (sysfs_typec),
so the CAF 23.2 vendor rule for the same path conflicts ("Found conflicting genfscon
rules"). Drop the duplicate; the more specific /class/typec/usbc0 rule stays.
"""
PATH = "device/qcom/sepolicy_vndr/generic/vendor/common/genfs_contexts"
BAD = "genfscon sysfs /class/typec  "

lines = open(PATH).read().split("\n")
out, removed = [], 0
for l in lines:
    if l.startswith(BAD) and l.split()[2] == "/class/typec":
        removed += 1
        continue
    out.append(l)
if removed:
    open(PATH, "w").write("\n".join(out))
    print("removed %d duplicate genfscon rule(s) for /class/typec" % removed)
else:
    print("nothing to remove")
