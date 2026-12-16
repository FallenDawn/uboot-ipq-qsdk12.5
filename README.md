# AX3600 Recovery U-Boot

An independent development project for a recovery-oriented U-Boot build targeting the Xiaomi AX3600 (Qualcomm IPQ807x).

## Project direction

Use the AX3600-capable IPQ807x/QSDK 12.5 U-Boot project as the platform baseline, then develop AX3600-specific NAND recovery features. This repository is not a place to publish an unverified flash image.

## Planned capabilities

- Preserve the existing AX3600 boot, Ethernet, DHCP, failsafe entry, and web recovery environment.
- Read and display the detected NAND geometry and partition map.
- Provide read-only backup and export of critical partitions, especially ART.
- Add guarded ART and CDT restore/update flows only after the AX3600 partition layout and image formats are verified.
- Add NAND image / partition-table update support only after validating the AX3600 MIBIB layout and erase-block constraints.
- Add guarded U-Boot update support with image validation and explicit target checks.
- Add RAM-only initramfs/FIT boot support for recovery testing without writing flash.

## Safety rules

1. Never assume partition names, offsets, sizes, erase-block geometry, or image formats from another IPQ60xx device.
2. Never write ART, CDT, MIBIB, U-Boot, or other flash regions until the AX3600-specific layout and write path have been independently verified.
3. Implement and test read-only detection and backup before enabling any destructive operation.
4. RAM boot must not write to NAND.
5. Do not publish a flashable release until it has been built for the exact AX3600 target and tested with a documented recovery procedure.

## Current status

- [ ] Import and review the AX3600-capable IPQ807x/QSDK 12.5 baseline.
- [ ] Review upstream licenses and preserve required notices.
- [ ] Document the AX3600 NAND layout from device evidence.
- [ ] Implement read-only partition and NAND information pages.
- [ ] Implement and verify critical-partition backup.
- [ ] Develop guarded restore and recovery operations.
- [ ] Add build and artifact verification workflows.

## Required device evidence

Before implementing flash-writing operations, collect and review these read-only outputs from the target AX3600:

- `cat /proc/mtd`
- `cat /proc/cmdline`
- `dmesg | grep -i nand`
- `fw_printenv` (redact MAC addresses, serial numbers, keys, tokens, and other private values before sharing)

The running firmware's partition map is evidence, not by itself proof that every U-Boot write target is safe. Cross-check it against the bootloader's actual NAND geometry and partition definitions.

## Disclaimer

This project is experimental. An incorrect bootloader or calibration-partition write can permanently brick the router or destroy device-specific radio calibration data. Use only verified backups and device-specific images.
