#!/usr/bin/env python3
"""Legacy CAF audio called the DSP param type CONFIG_SET; the bengal 5.15 kernel header
<sound/audio_effects.h> names the same value AUDIO_EFFECTS_CONFIG_SET. Use the header
name so post_proc/effect_api.c builds on the non-GKI path without forcing the GKI code.
"""
PATH = "hardware/qcom-caf/sm8250/audio/post_proc/effect_api.c"
old = "    config_param = CONFIG_SET;"
new = "    config_param = AUDIO_EFFECTS_CONFIG_SET;  // CONFIG_SET in older CAF kernels"

s = open(PATH).read()
if new in s:
    print("effect_api.c already patched")
elif old in s:
    open(PATH, "w").write(s.replace(old, new, 1))
    print("effect_api.c: CONFIG_SET -> AUDIO_EFFECTS_CONFIG_SET")
else:
    print("pattern not found")
