#!/usr/bin/env python3
"""Force the full QTI private_handle_t for bengal.

BoardConfigQcom only enables gralloc_handle_has_reserved_size for 5.10+ platforms, but the
bengal (SM6225) display HAL we build from the 23.2 CAF tree needs it. Overriding from the
device BoardConfig is too late (the soong_config_set calls already ran), so patch the file
that owns the decision.
"""
PATH = "hardware/qcom-caf/common/BoardConfigQcom.mk"
MARK = "TARGET_GRALLOC_HANDLE_HAS_RESERVED_SIZE"

s = open(PATH).read()
if "bengal needs the full private_handle_t" in s:
    print("already patched")
    raise SystemExit

anchor = "$(call soong_config_set,qtidisplay,gralloc_handle_has_custom_content_md_reserved_size,$(TARGET_GRALLOC_HANDLE_HAS_CUSTOM_CONTENT_MD_RESERVED_SIZE))"
ins = """# bengal needs the full private_handle_t (23.2 display HAL)
ifeq ($(TARGET_BOARD_PLATFORM),bengal)
    TARGET_GRALLOC_HANDLE_HAS_CUSTOM_CONTENT_MD_RESERVED_SIZE := true
    TARGET_GRALLOC_HANDLE_HAS_RESERVED_SIZE := true
endif
"""
if anchor not in s:
    raise SystemExit("anchor not found")
open(PATH, "w").write(s.replace(anchor, ins + anchor, 1))
print("patched BoardConfigQcom for bengal")
