#!/usr/bin/env python3
"""The bengal kernel UAPI declares sde_drm_csc_v1.ctm_coeff as __s64 (long long),
so "%" PRId64 (which expands to %ld for int64_t on arm64 bionic) trips -Wformat.
Print it as long long instead.
"""
PATH = "hardware/qcom-caf/sm8250/display/sdm/libs/core/drm/hw_device_drm.cpp"
old = 'DLOGV_IF(kTagDriverConfig, " DGM csc_v1[%d] = %" PRId64, i, csc_v1->ctm_coeff[i]);'
new = 'DLOGV_IF(kTagDriverConfig, " DGM csc_v1[%d] = %lld", i, (long long)csc_v1->ctm_coeff[i]);'

s = open(PATH).read()
if new in s:
    print("already patched")
elif old in s:
    open(PATH, "w").write(s.replace(old, new, 1))
    print("patched ctm_coeff logging format")
else:
    print("pattern not found")
