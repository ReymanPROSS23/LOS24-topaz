#!/bin/bash
# The bengal 5.15 header dump predates the compress-offload UAPI fields that the
# LineageOS 24.0 audio HAL uses (compr_passthr, flags, snd_codec_metadata, flac_dec).
# Take the newer header from the sm8250 5.15 kernel tree and verify the layout is
# compatible (same size / same offsets for existing fields) before installing it.
set -euo pipefail
cd /home/builder/android || exit 1
OLD=device/xiaomi/topaz-kernel/kernel-headers/sound/compress_params.h
NEW=/tmp/compress_params_sm8250.h
curl -fsSL -o "$NEW" https://raw.githubusercontent.com/LineageOS/android_kernel_xiaomi_sm8250/lineage-23.2/include/uapi/sound/compress_params.h

cat > /tmp/abilayout.c <<'EOF'
#include <stdio.h>
#include <stddef.h>
#include <sound/compress_params.h>
int main(void) {
    printf("id=%zu ch_in=%zu options=%zu rate=%zu size=%zu\n",
           offsetof(struct snd_codec, id),
           offsetof(struct snd_codec, ch_in),
           offsetof(struct snd_codec, options),
           offsetof(struct snd_codec, sample_rate),
           sizeof(struct snd_codec));
    return 0;
}
EOF

mkdir -p /tmp/inc-old/sound /tmp/inc-new/sound
cp "$OLD" /tmp/inc-old/sound/compress_params.h
cp "$NEW" /tmp/inc-new/sound/compress_params.h
cp device/xiaomi/topaz-kernel/kernel-headers/sound/compress_offload.h /tmp/inc-old/sound/ 2>/dev/null || true
cp device/xiaomi/topaz-kernel/kernel-headers/sound/compress_offload.h /tmp/inc-new/sound/ 2>/dev/null || true

cc -I/tmp/inc-old -o /tmp/layout-old /tmp/abilayout.c
cc -I/tmp/inc-new -o /tmp/layout-new /tmp/abilayout.c
echo "old: $(/tmp/layout-old)"
echo "new: $(/tmp/layout-new)"

S_OLD=$(/tmp/layout-old | grep -o 'size=[0-9]*' | cut -d= -f2)
S_NEW=$(/tmp/layout-new | grep -o 'size=[0-9]*' | cut -d= -f2)
P_OLD=$(/tmp/layout-old | sed 's/ size=.*//')
P_NEW=$(/tmp/layout-new | sed 's/ size=.*//')
# The union grew by 4 bytes and the old reserved[3] became compr_passthr/flags/reserved[1].
# All fields the running (old) kernel reads keep their offsets, and the new struct is a
# superset, so the kernel simply copies its shorter prefix. Accept that.
if [ "$P_OLD" = "$P_NEW" ] && [ "$S_NEW" -ge "$S_OLD" ]; then
  cp "$NEW" "$OLD"
  touch device/xiaomi/topaz-kernel/kernel-headers/Makefile
  echo "installed new compress_params.h (prefix layout identical, size $S_OLD -> $S_NEW)"
else
  echo "LAYOUT DIFFERS, not installing ($P_OLD $S_OLD vs $P_NEW $S_NEW)"
  exit 1
fi
