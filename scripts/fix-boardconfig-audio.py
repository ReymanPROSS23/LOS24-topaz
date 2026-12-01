#!/usr/bin/env python3
"""Keep topaz on the non-GKI audio code path.

The bengal 5.15 kernel header dump predates several pieces of the GKI audio UAPI
(SND_AUDIOCODEC_MP2/AC3/EAC3/DTS, struct snd_codec_metadata, COMPRESSED_TIMESTAMP_FLAG),
and the stock vendor audio HAL was built against exactly this UAPI. So do not force
AUDIO_FEATURE_ENABLED_GKI (it was added earlier while chasing CONFIG_SET); instead the
one legacy symbol the 24.0 HAL still uses is defined in effect_api.c.

This script removes the AUDIO_FEATURE_ENABLED_GKI lines added earlier.
"""
PATH = "device/xiaomi/topaz/BoardConfig.mk"
lines = open(PATH).read().split("\n")
out, removed = [], 0
for l in lines:
    if l.startswith("AUDIO_FEATURE_ENABLED_GKI") or l.startswith(
            "# bengal 5.15 ships audio as DLKM modules"):
        removed += 1
        continue
    out.append(l)
if removed:
    open(PATH, "w").write("\n".join(out))
    print("removed %d GKI audio line(s) from BoardConfig.mk" % removed)
else:
    print("BoardConfig.mk: no GKI audio lines")
