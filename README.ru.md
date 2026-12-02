# LineageOS 24.0 для Redmi Note 12 4G NFC (`topaz`)

[English](README.md) | **Русский**

Неофициальная сборка LineageOS 24.0 (Android 17) для **Redmi Note 12 4G NFC** —
`topaz`, Qualcomm SM6225 (Khaje). Проверена на реальном устройстве.

## Статус: alpha (релиз `alpha-3`)

Работает: загрузка, экран и тач, звук (динамик, микрофон, звонки, рингтон),
камера, фонарь, отпечаток, LTE, Wi-Fi, вибрация (одиночная, waveform, рисунки
звонков), NFC (включая оплату), установка OTA через recovery (adb sideload) и
через OrangeFox, а также штатное Lineage recovery с рабочими USB/adb/sideload.

Известные проблемы:

- **Bluetooth A2DP** — сопряжение работает, но вывод звука на наушники ещё не
  проверен; в прошлых сборках отваливался AV-канал (`avdt_on_l2cap_error`).
  LE Audio не проверялся.
- **AOD** — экран остаётся в `DOZE` (без `DOZE_SUSPEND`), поэтому с включённым
  AOD устройство не уходит в suspend: расход батареи выше. Если выключить AOD,
  обычное поведение экрана возвращается.
- **Предустановленные haptics** — LED-HAL вибратора не отдаёт готовые эффекты,
  поэтому `CLICK`/`TICK`/`RINGTONE_*` фреймворк игнорирует. Waveform-эффекты
  (уведомления, звонки, свои рисунки) работают.
- **Scoped storage** — приложениям, которым нужен «Доступ ко всем файлам»
  (например, VLC), по умолчанию он запрещён: воспроизведение зависнет, пока не
  выдать доступ в *Настройки → Приложения → <приложение> → Специальный доступ →
  Доступ ко всем файлам*.

## Установка

Два проверенных пути.

### 1. Lineage recovery + sideload (рекомендуется)

Прошить набор образов из релиза (`LOS24-alpha3-fastboot-images.zip`) на оба
слота, затем загрузиться в recovery:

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

fastboot reboot recovery          # должно появиться меню Lineage recovery
# в recovery: Apply update -> Apply from ADB
adb sideload LOS24-*.zip
```

При переходе с другой прошивки (Android 15 и ниже) **обязателен сброс данных**:
в recovery `Factory reset` → `Format data/factory reset`.

### 2. OrangeFox

OrangeFox R12 для `topaz` сам ставит payload-OTA: `Install` → zip, затем
`Wipe` → `Format Data` → `Reboot`.

### Телефон ушёл в fastboot?

```bash
fastboot set_active a
fastboot erase misc
fastboot reboot
```

## Про recovery

Recovery на `topaz` обязан быть **ramdisk-only** (ядро берётся из `boot`) и
содержать исправленный `init.recovery.qcom.rc`: наш контроллер USB называется
`4e00000.dwc3`, а rc, унаследованный от дерева 23.2, ждал `a600000.dwc3` —
init залипал, и USB/adb/sideload не поднимались. Оба фикса уже в
`device/xiaomi/topaz` (`BoardConfig.mk`, `rootdir/etc/init.recovery.qcom.rc`).

## Заметки по железу

- **Вибрация** — QTI HAL вибратора должен работать под пользователем `system`:
  AOSP `init.rc` забирает `/sys/class/leds/vibrator/*` как `system:system 0660`,
  а root-HAL без `CAP_DAC_OVERRIDE` получает `EACCES` и молча уходит в
  input-ff фолбэк (фреймворк при этом пишет «finished»).
- **Display HAL** — `hardware/qcom-caf/sm6225/display`, ядро без ION (только
  DMABUF heaps), `vendor.gralloc.use_dma_buf_heaps=1`.
- **Power HAL** — SELinux-метка `hal_power_default_exec`.
- **Аудио** — полный стек 23.2 из исходников (`graphservices` + `agm` + `pal`),
  фикс `usecaseIdLUT`, `AUDIO_FEATURE_ENABLED_EC_REF_CAPTURE`, микшер SM6225.
- **Отпечаток** — пустой keylayout для gesture-устройства `uinput-goodix`.

## Структура

| Путь | Содержимое |
| --- | --- |
| `README.md` / `README.ru.md` | документация на английском / русском |
| `manifests/topaz-local.xml` | локальный манифест (device tree, ядро, блобы, CAF HAL) |
| `scripts/` | идемпотентные фиксы порта (`apply-all-fixes.sh`, ...) |
| `sources/device_topaz/` | наше дерево устройства (`device/xiaomi/topaz`) |
| `out/` | артефакты сборки (не в git) |

Prebuilt-ядро, модули и вендорские блобы в git не хранятся — они берутся из
публичных репозиториев ниже.

## Сборка

```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-24.0
mkdir -p .repo/local_manifests
cp manifests/topaz-local.xml .repo/local_manifests/
repo sync -j8 --force-sync

# наше дерево + фиксы
rsync -a sources/device_topaz/ device/xiaomi/topaz/
bash scripts/apply-all-fixes.sh
bash scripts/apply-device-fixes.sh

source build/envsetup.sh
export TARGET_UNOFFICIAL_BUILD_ID=LOS24-alpha
breakfast topaz
m bacon -j12
```

Требования и замечания:

- prebuilt-ядро/модули и вендорские блобы берутся из
  [`xiaomi-topaz-dev`](https://github.com/xiaomi-topaz-dev)
  (`android_device_xiaomi_topaz-kernel`, `proprietary_vendor_xiaomi_topaz`);
- CAF HAL для SM6225 остаются на ветках `lineage-23.2-caf-sm6225`;
- `aw87xxx_acf.bin` (калибровка усилителя динамика) нужно вытащить из своего
  стокового ROM в `device/xiaomi/topaz/configs/firmware/`;
- сборки подписаны тестовыми ключами (не годятся для блокировки загрузчика и
  Play Integrity).

## Релизы

Сборки публикуются как GitHub-релизы этого репозитория (zip + набор образов для
fastboot + recovery). Актуальный: [`alpha-3`](https://github.com/ReymanPROSS23/LOS24-topaz/releases/tag/alpha-3).

## Благодарности

Порт и поддержка — [ReymanPROSS23](https://github.com/ReymanPROSS23)
([Telegram](https://t.me/ReymanPROSS23)).

На основе LineageOS 24.0 и дерева устройства
[xiaomi-topaz-dev](https://github.com/xiaomi-topaz-dev).

