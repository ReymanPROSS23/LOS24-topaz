# LineageOS 24.0 for Redmi Note 12 4G NFC (`topaz`)

Unofficial LineageOS 24.0 (Android 17) build for the **Redmi Note 12 4G NFC** —
`topaz`, Qualcomm SM6225 (Khaje). Tested on a real device.

## Status: alpha

Working: boot, display/touch, sound (speaker, mic, calls, ringtone), camera,
fingerprint, NFC (including payments), LTE, Wi-Fi, vibration (one-shot, waveform,
lock screen / call patterns).

Known issues:

- **Bluetooth A2DP** — pairing works, but the AV channel drops
  (`avdt_on_l2cap_error`). The controller firmware lives in the `bluetooth`
  partition (`/vendor/bt_firmware/image/`) and is present; the failure is in the
  host stack/offload, still under investigation. LE Audio untested.
- **Predefined haptics** — the QTI LED vibrator HAL (`vendor.qti.vibrator.service`)
  reports no prebaked effects, so `CLICK`/`TICK`/`RINGTONE_*` effects are ignored
  by the framework. Waveform effects (notifications, calls, custom patterns) work.
- **Vibrate when ringing** is off in the default settings; enable
  *Settings → Sound & vibration → Vibrate for calls*.
- **AOD** — the display stays in `DOZE` (no `DOZE_SUSPEND`), so the device does
  not enter suspend while AOD is on: higher battery drain than on devices with a
  suspended doze mode. Turning AOD off restores normal screen-off behaviour.
- **Scoped storage** — apps that need "All files access" (e.g. VLC) have it
  denied by default and will hang on playback until granted in
  *Settings → Apps → <app> → Special access → All files access*.

## Layout

| Path | Contents |
| --- | --- |
| `README.md` | this file |
| `manifests/topaz-local.xml` | local manifest (device tree, kernel, blobs, CAF HALs) |
| `scripts/` | idempotent port fixes (`apply-all-fixes.sh`, `apply-device-fixes.sh`, …) |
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
- flashing: `fastboot flash -S 256M super super.img` with `boot`/`vendor_boot`
  from the same build, or `adb sideload` the OTA zip from Lineage recovery.

## Notes on the port

- display HAL: `hardware/qcom-caf/sm6225/display`, kernel without ION
  (DMABUF heaps only), `vendor.gralloc.use_dma_buf_heaps=1`;
- power HAL: SELinux label `hal_power_default_exec`;
- audio: full 23.2 stack built from source (`graphservices` + `agm` + `pal`),
  `usecaseIdLUT` fix, `AUDIO_FEATURE_ENABLED_EC_REF_CAPTURE`, SM6225 mixer;
- fingerprint: empty keylayout for the `uinput-goodix` gesture device.

## Credits

Ported and maintained by [ReymanPROSS23](https://github.com/ReymanPROSS23)
([Telegram](https://t.me/ReymanPROSS23)).

Based on LineageOS 24.0 and the [xiaomi-topaz-dev](https://github.com/xiaomi-topaz-dev)
device tree.

## Установка (alpha-3)

Два равноценных пути, оба проверены на устройстве.

### 1. Через Lineage recovery + sideload (рекомендуется)

```ash
# из папки с образами релиза (boot.img, vendor_boot.img, dtbo.img, init_boot.img,
# recovery.img, vbmeta.img, vbmeta_system.img)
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

fastboot reboot recovery     # должно подняться меню Lineage recovery
# в recovery: Apply update -> Apply from ADB
adb sideload LOS24-*.zip
```

При переходе с другой прошивки (Android 15 и ниже) **обязателен сброс данных**:
в recovery Factory reset -> Format data/factory reset.

### 2. Через OrangeFox

OrangeFox R12 для 	opaz ставит payload-OTA сам: Install -> zip -> затем
Wipe -> Format Data -> Reboot. Проверено.

### Если телефон ушёл в fastboot и не грузится

`ash
fastboot set_active a
fastboot erase misc
fastboot reboot
`

## Recovery

Recovery на 	opaz обязан быть **ramdisk-only** (ядро берётся из oot) и
содержать исправленный init.recovery.qcom.rc: наш контроллер USB называется
4e00000.dwc3, а унаследованный от 23.2 rc ждал 600000.dwc3, из-за чего
init залипал и USB/adb/sideload в recovery не работали. Оба фикса уже в
device/xiaomi/topaz (BoardConfig.mk, 
ootdir/etc/init.recovery.qcom.rc).
