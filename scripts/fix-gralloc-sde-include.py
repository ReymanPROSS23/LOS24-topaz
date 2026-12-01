#!/usr/bin/env python3
"""gralloc (LOS 24.0 sm8250 display HAL) needs the QCOM DRM format modifiers
(DRM_FORMAT_MOD_QCOM_TILE/DX/TIGHT), which the bengal 5.15 kernel exports from
<drm/sde_drm.h>. Upstream expects them via drm_fourcc.h; include sde_drm.h too.
"""
import os
import sys

FILES = [
    "hardware/qcom-caf/sm8250/display/gralloc/gr_utils.cpp",
    "hardware/qcom-caf/sm8250/display/gralloc/gr_adreno_info.cpp",
    "hardware/qcom-caf/sm8250/display/gralloc/gr_buf_mgr.cpp",
]
INC = "#include <drm/sde_drm.h>\n"

for f in FILES:
    if not os.path.exists(f):
        continue
    s = open(f).read()
    if INC in s:
        print("already patched:", f)
        continue
    anchor = "#include <drm/drm_fourcc.h>\n"
    if anchor in s:
        s = s.replace(anchor, anchor + "\n" + INC, 1)
        open(f, "w").write(s)
        print("added sde_drm.h include to", f)
    else:
        print("no anchor, skipped:", f)
