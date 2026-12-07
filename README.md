# Feather for OnePlus 9 Pro LE2123 (lemonadep)

Source: https://github.com/abh1-0/sm8350/tree/c151dcb450b2dd51f5f5248f1689e36ab03a6578

The requested feather branch currently builds 5.4.302-Feather, not 5.4.254.
Existing SukiSU Ultra (40893, v4.1.3-6c5603f0@builtin) and SUSFS 2.2.0 are used unchanged.
Configuration: vendor/lahaina-qgki_defconfig.
Toolchain: official AOSP Clang r563880c (21.0.0).
Kernel and AnyKernel3 checkouts use depth=1. No local kernel checkout or compiler is required.

## Compatibility status

Intended hardware is supported by this source. Exact ReVork OOS16 compatibility is unverified:
no firmware images, running config, or vendor module symbol versions were supplied.
A successful compilation does not verify booting, camera, Wi-Fi, audio, charging, or module ABI.
CONFIG_MODVERSIONS is enabled; compare shipped vendor modules with the resulting Module.symvers.
Do not force-load incompatible modules or suppress ABI checks.

The source packaging recipe includes Image, an aligned 3-entry lahaina DTB blob, and a 4-entry DTBO table containing lemonadep overlays.
It updates the selected slot's boot, vendor_boot and dtbo.
Preserve the exact current images of all three partitions before installation.
A temporary fastboot boot test of only boot.img does not validate this three-partition package.

## Backup before manual installation

With current working root, USB debugging and authorized adb:
download backup-readonly.sh, review it, then run: sh backup-readonly.sh
It only reads the phone and copies the active slot's boot, vendor_boot and dtbo to the computer.
It checks each image length against its partition size and writes SHA256SUMS and slot.txt.
Also keep your current working recovery and exact ROM installer.
If no working root is available, make equivalent partition backups in a compatible recovery before installation.
No backup has been taken by this workflow.

## Manual rollback

Read slot.txt from your backup. In bootloader fastboot, check:
```sh
fastboot devices
fastboot getvar current-slot
```

If your backup was slot _a, restore that same slot explicitly:
```sh
fastboot flash boot_a boot_a.img
fastboot flash vendor_boot_a vendor_boot_a.img
fastboot flash dtbo_a dtbo_a.img
fastboot reboot
```

For an _b backup, substitute boot_b/vendor_boot_b/dtbo_b and their matching files.
Use images saved together from the same working ROM installation and slot.
If the current slot differs, stop and establish which slot was modified before restoring.
Do not blindly switch slots, flash both slots, erase data, relock the bootloader, or flash a stock image from a different ROM.
These commands are instructions only; neither workflow connects to or flashes the phone.

## Manager

The separate manager workflow obtains SukiSU Ultra 4.1.3 (40796), verifies its APK signature using apksigner,
and requires the signing certificate SHA-256 accepted by this kernel:
947ae944f3de4ed4c21a7e4f7953ecf351bfa2b36239da37a34111ad29993eef.
It also checks package com.sukisu.ultra and versionCode 40796 before uploading.
Historical official Ultra releases may be unavailable following the upstream rebrand; a mirror is used only if the official download fails.
A matching certificate establishes signing identity, not runtime compatibility.
Use the manager to manage this builtin root. Do not select GKI/LKM installation or patch boot/init_boot.
