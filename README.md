# LineageOS 24.0 for Redmi Note 12 4G NFC (`topaz`)

**English** | [Русский](README.ru.md)

Unofficial LineageOS 24.0 (Android 17) build for the **Redmi Note 12 4G NFC** —
`topaz`, Qualcomm SM6225 (Khaje). Tested on a real device.

## Status: alpha (release `alpha-3`)

Working: boot, display/touch, sound (speaker, mic, calls, ringtone), camera,
flashlight, fingerprint, LTE, Wi-Fi, vibration (one-shot, waveform, call
patterns), NFC (including payments), OTA install via recovery (adb sideload) and
via OrangeFox, and a working Lineage recovery with USB/adb/sideload.

Known issues:

- **Bluetooth A2DP** — pairing works, but audio routing to headphones has not
  been verified yet; earlier builds dropped the AV channel
  (`avdt_on_l2cap_error`). LE Audio untested.
- **AOD** — the display stays in `DOZE` (no `DOZE_SUSPEND`), so the device does
  not enter suspend while AOD is on: higher battery drain than on devices with a
  suspended doze mode. Turning AOD off restores normal screen-off behaviour.
- **Predefined haptics** — the QTI LED vibrator HAL reports no prebaked effects,
  so `CLICK`/`TICK`/`RINGTONE_*` effects are ignored by the framework. Waveform
  effects (notifications, calls, custom patterns) work.
- **Scoped storage** — apps that need "All files access" (e.g. VLC) have it
  denied by default and will hang on playback until granted in
  *Settings → Apps → <app> → Special access → All files access*.

## Installation

Two supported paths, both verified on the device.

### 1. Lineage recovery + sideload (recommended)

Flash the image set from the release (`LOS24-alpha3-fastboot-images.zip`) to both
slots, then boot the recovery:

```bash
fastboot flash boot_a boot.img
fastboot flash boot_b boot.img
fastboot flash vendor_boot_a vendor_boot.img
fastboot flash vendor_boot_b vendor_boot.img
fastboot flash dtbo_a dtbo.img
fastboot flash dtbo_b dtbo.img
fastboot flash init_boot_a init_boot.img
fastboot flash init_boot_b init_boot.img
fastboot flash recovery_a recovery.img
fastboot flash recovery_b recovery.img
fastboot flash vbmeta_a vbmeta.img
fastboot flash vbmeta_b vbmeta.img
fastboot flash vbmeta_system_a vbmeta_system.img
fastboot flash vbmeta_system_b vbmeta_system.img

fastboot reboot recovery          # Lineage recovery menu must appear
# in recovery: Apply update -> Apply from ADB
adb sideload LOS24-*.zip
```

When coming from another ROM (Android 15 or older) a **data wipe is mandatory**:
in recovery `Factory reset` → `Format data/factory reset`.

### 2. OrangeFox

OrangeFox R12 for `topaz` flashes payload OTAs itself: `Install` → zip, then
`Wipe` → `Format Data` → `Reboot`.

### Stuck in fastboot?

```bash
fastboot set_active a
fastboot erase misc
fastboot reboot
```

## Recovery notes

Recovery on `topaz` must be a **ramdisk-only** image (the kernel comes from
`boot`), and it needs the patched `init.recovery.qcom.rc`: our USB controller is
`4e00000.dwc3` while the rc inherited from the 23.2 tree waited for
`a600000.dwc3`, so init blocked and USB/adb/sideload never came up. Both fixes
are already part of `device/xiaomi/topaz` (`BoardConfig.mk`,
`rootdir/etc/init.recovery.qcom.rc`).

## Hardware notes

- **Vibration** — the QTI vibrator HAL must run as the `system` user: AOSP
  `init.rc` owns `/sys/class/leds/vibrator/*` as `system:system 0660`, and a
  root HAL without `CAP_DAC_OVERRIDE` gets `EACCES` and silently falls back to
  the input force-feedback path (the framework still reports "finished").
- **Display HAL** — `hardware/qcom-caf/sm6225/display`, kernel without ION
  (DMABUF heaps only), `vendor.gralloc.use_dma_buf_heaps=1`.
- **Power HAL** — SELinux label `hal_power_default_exec`.
- **Audio** — full 23.2 stack built from source (`graphservices` + `agm` + `pal`),
  `usecaseIdLUT` fix, `AUDIO_FEATURE_ENABLED_EC_REF_CAPTURE`, SM6225 mixer.
- **Fingerprint** — empty keylayout for the `uinput-goodix` gesture device.

## Layout

| Path | Contents |
| --- | --- |
| `README.md` / `README.ru.md` | English / Russian documentation |
| `manifests/topaz-local.xml` | local manifest (device tree, kernel, blobs, CAF HALs) |
| `scripts/` | idempotent port fixes (`apply-all-fixes.sh`, ...) |
| `sources/device_topaz/` | our device tree (`device/xiaomi/topaz`) |
| `out/` | build artifacts (not in git) |

Prebuilt kernel, modules and vendor blobs are not stored in git — they come from
the public repositories below.

## Building

```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-24.0
mkdir -p .repo/local_manifests
cp manifests/topaz-local.xml .repo/local_manifests/
repo sync -j8 --force-sync

# our device tree + fixes
rsync -a sources/device_topaz/ device/xiaomi/topaz/
bash scripts/apply-all-fixes.sh
bash scripts/apply-device-fixes.sh

source build/envsetup.sh
export TARGET_UNOFFICIAL_BUILD_ID=LOS24-alpha
breakfast topaz
m bacon -j12
```

Requirements and notes:

- the prebuilt kernel/modules and vendor blobs are taken from
  [`xiaomi-topaz-dev`](https://github.com/xiaomi-topaz-dev)
  (`android_device_xiaomi_topaz-kernel`, `proprietary_vendor_xiaomi_topaz`);
- CAF HALs for SM6225 stay on their `lineage-23.2-caf-sm6225` branches;
- `aw87xxx_acf.bin` (speaker amplifier calibration) must be extracted from your
  own stock ROM into `device/xiaomi/topaz/configs/firmware/`;
- builds use test keys (not suitable for locking the bootloader or for
  Play Integrity).

## Releases

Builds are published as GitHub releases of this repository (zip + fastboot image
set + recovery). Latest: [`alpha-3`](https://github.com/ReymanPROSS23/LOS24-topaz/releases/tag/alpha-3).

## Credits

Ported and maintained by [ReymanPROSS23](https://github.com/ReymanPROSS23)
([Telegram](https://t.me/ReymanPROSS23)).

Based on LineageOS 24.0 and the [xiaomi-topaz-dev](https://github.com/xiaomi-topaz-dev)
device tree.

