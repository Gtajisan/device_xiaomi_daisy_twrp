# TWRP Device Tree — Xiaomi Mi A2 Lite (daisy)

| Property       | Value                              |
|----------------|------------------------------------|
| Device         | Xiaomi Mi A2 Lite / Redmi 6 Pro    |
| Codename       | daisy                              |
| SoC            | Qualcomm Snapdragon 625 (MSM8953)  |
| Architecture   | ARM64                              |
| Partition type | A/B (recovery-as-boot)             |
| Encryption     | FBE + ICE (Android 10, MIUI V11)   |
| TWRP version   | 3.7+                               |

## Prerequisites

- AOSP / minimal TWRP manifest (android-12.1 branch)
- `repo` tool installed
- ~50 GB free disk space

## Syncing the tree

```bash
repo init -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git \
    -b twrp-12.1 --depth=1
repo sync -j$(nproc) --no-clone-bundle --no-tags

# Place this device tree at:
# device/xiaomi/daisy
git clone https://github.com/Gtajisan/device_xiaomi_daisy_twrp \
    device/xiaomi/daisy --branch daisy-12.1
```

## Building

```bash
source build/envsetup.sh
lunch twrp_daisy-eng
mka recoveryimage
```

The output image is at:
```
out/target/product/daisy/recovery.img
```

## Flashing (fastboot)

```bash
# Boot to fastboot first (Power + Vol Down)
fastboot flash boot recovery.img     # daisy is A/B: flash to boot slot
fastboot reboot
```

## Key fixes applied (daisy-12.1)

### Decryption (FBE/ICE)
- **recovery.fstab**: Added `fileencryption=ice` and `quota` flags to both
  f2fs and ext4 userdata entries — TWRP needs these to identify ICE-based FBE
  and mount `/data` correctly for decryption.
- **BoardConfig.mk**: Set `TW_USE_FSCRYPT_POLICY := 1` (Android 10 uses
  fscrypt policy v1; v2 is Android 11+). Removed `TW_INCLUDE_FBE_METADATA_DECRYPT`
  because daisy has no dedicated metadata partition.
- **init.recovery.qcom.rc**: Removed duplicate `qcom-decrypt` service that
  was running the same `prepdecrypt.sh` simultaneously as `prepdecrypt` —
  the race condition corrupted the crypto-ready signal.

### Partition / fstab
- **recovery.fstab**: Converted from old TWRP `flags=` syntax to standard
  Linux fstab format (required by TWRP 3.7+). Fixed SD card platform path
  `7864900.sdhci` → `7824900.sdhci` to match kernel `androidboot.bootdevice`.
  Added `slotselect` to modem entry for proper A/B slot handling.

### BoardConfig
- Added `boot` to `AB_OTA_PARTITIONS` (required for A/B OTA).
- Added correct partition sizes from main device tree
  (SYSTEM: 2684354560, VENDOR: 805306368).
- Removed duplicate `ALLOW_MISSING_DEPENDENCIES` and duplicate
  `VENDOR_SECURITY_PATCH` assignments.
- Fixed `TARGET_RECOVERY_PIXEL_FORMAT` — removed spurious extra quotes.
- Added `TW_DEVICE_VERSION`.

### Build system
- **gpt-utils/Android.mk**: Removed dependency on generated kernel headers
  (`TARGET_COMPILE_WITH_MSM_KERNEL` guard) — ports the same fix applied to
  the tissot cousin tree; prevents build failure when KERNEL_OBJ intermediates
  are absent.

## References

- Cousin device (tissot, same SoC): https://github.com/Mi-Thorium/twrp_device_xiaomi_tissot
- Main device tree (hardware ground truth): https://github.com/ximi-daisy-test/android_device_xiaomi_daisy
