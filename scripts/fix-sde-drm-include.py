#!/usr/bin/env python3
"""The bengal 5.15 kernel exports the SDE display UAPI in <drm/sde_drm.h>
(struct drm_panel_hdr_properties, drm_msm_ext_hdr_properties), while the
LineageOS 24.0 sm8250 display HAL only includes that header for KERNEL_5_4.
Drop the guard so the header is always included.
"""
import re

FILES = [
    "hardware/qcom-caf/sm8250/display/libdrmutils/drm_interface.h",
    "hardware/qcom-caf/sm8250/display/libdrmutils/drm_master.cpp",
]

pat = re.compile(r"#ifdef KERNEL_5_4\n(#include <drm/sde_drm\.h>\n)#endif\n")

for f in FILES:
    s = open(f).read()
    if pat.search(s):
        open(f, "w").write(pat.sub(r"\1", s, count=1))
        print("unguarded sde_drm.h include in", f)
    else:
        print("already patched or pattern missing:", f)
