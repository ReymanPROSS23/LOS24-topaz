# LOS24 alpha — release notes

## Русский

Unofficial LineageOS 24.0 (Android 17) для Redmi Note 12 4G NFC (`topaz`, Qualcomm SM6225).

**Работает:** загрузка, экран/тач, звук (динамик, микрофон, звонки, рингтон),
камера, отпечаток, NFC (включая оплату), LTE, Wi-Fi, вибрация (one-shot, waveform).

**Что нового в alpha-2:** исправлена вибрация — HAL работал от `system`, а узлы
`/sys/class/leds/vibrator/*` создавались `root:root 0644`, поэтому HAL молча
возвращал «успех» и не дёргал мотор. Права выдаются правилами
`/vendor/etc/ueventd.rc` (`0660 system system`).

**Известные проблемы:**

- **Bluetooth A2DP** — сопряжение проходит, но AV-канал падает
  (`avdt_on_l2cap_error`). Прошивка контроллера на месте
  (`/vendor/bt_firmware/image/`), причина в host stack/offload; нужен тест с
  A2DP-гарнитурой. LE Audio не проверялся.
- **Предустановленные haptics** (`CLICK`, `TICK`, `RINGTONE_*`) не поддерживаются
  LED-HAL вибратора; waveform-эффекты (уведомления, звонки, свои паттерны) работают.
- **Вибрация при звонке** выключена по умолчанию:
  Настройки → Звук и вибрация → Вибрация при звонке.
- **AOD** — панель остаётся в `DOZE` без `DOZE_SUSPEND`, устройство не уходит в
  suspend, расход выше. С выключенным AOD экран гаснет полностью (но уведомления
  его не будят — логика Android).
- **Scoped storage** — приложениям, которым нужен доступ ко всем файлам (VLC и
  подобные), его надо выдать: Настройки → Приложения → <приложение> →
  Специальный доступ → Доступ ко всем файлам.

**Установка:** разблокированный загрузчик, прошивка HyperOS 2.x, вайп данных при
первой установке.

```bash
fastboot flash boot boot.img
fastboot flash vendor_boot vendor_boot.img
fastboot reboot recovery
adb sideload LOS24-24.0-topaz-alpha-*.zip
```

или `fastboot flash -S 256M super super.img`.

## English

Unofficial LineageOS 24.0 (Android 17) for Redmi Note 12 4G NFC (`topaz`, SM6225).

**Working:** boot, display/touch, sound (speaker, mic, calls, ringtone), camera,
fingerprint, NFC (payments), LTE, Wi-Fi, vibration (one-shot, waveform).

**New in alpha-2:** vibration fixed — the HAL runs as `system` while
`/sys/class/leds/vibrator/*` were created `root:root 0644`, so the HAL returned
"success" without driving the motor. Permissions are now set by
`/vendor/etc/ueventd.rc` (`0660 system system`).

**Known issues:** Bluetooth A2DP drops the AV channel (controller firmware is
present; host stack/offload investigation pending, A2DP headset required);
predefined haptics (`CLICK`/`TICK`/`RINGTONE_*`) unsupported by the LED vibrator
HAL; "Vibrate for calls" is off by default; AOD stays in `DOZE` without
`DOZE_SUSPEND` so the device never suspends; apps needing all-files access
(VLC) must be granted it manually.

**Install:** unlocked bootloader, HyperOS 2.x firmware, wipe data on first install.

```bash
fastboot flash boot boot.img
fastboot flash vendor_boot vendor_boot.img
fastboot reboot recovery
adb sideload LOS24-24.0-topaz-alpha-*.zip
```

## alpha-3 (2026-12-02)

- **Recovery**: собран ramdisk-only (`BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true`) — только
  такой образ принимает бутлоадер topaz. Исправлен USB в recovery: rc ждал `a600000.dwc3`,
  наше ядро отдаёт `4e00000.dwc3`. Теперь adb и sideload работают в recovery на обоих слотах.
- **Вибрация**: HAL вибратора переведён на `user system` (AOSP init.rc отдаёт узлы
  `/sys/class/leds/vibrator/*` группе `system`). Раньше HAL под root без `CAP_DAC_OVERRIDE`
  получал EACCES и молча уходил в input-ff фолбэк — framework писал «finished», мотор молчал.
- Проверено: установка OTA-зипа через Lineage recovery (sideload) и через OrangeFox; вибрация
  (one-shot, waveform, звонки), звук/микрофон/звонки, фонарь.
- `recovery.img` в релизе — тот же образ, что и в payload зипа, отдельно прошивать не обязательно,
  если вы уже на прошлой сборке.