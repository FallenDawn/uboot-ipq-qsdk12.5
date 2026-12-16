# AX3600 recovery feature audit

## Baseline and scope

The platform baseline is uBootKit for Qualcomm IPQ/QSDK 12.5, pinned in
`UPSTREAM.lock`. Its upstream device table explicitly includes
`ipq807x_xiaomi_ax3600`.

The baseline already contains much of the recovery functionality that was
previously implemented in the older IPQ60xx NAND project. The correct porting
task is therefore to audit and harden the existing implementation for AX3600,
not blindly transplant the older HTTP server.

## Existing implementation found in the pinned baseline

| Capability | Existing implementation | Initial assessment |
|---|---|---|
| AX3600 target | `build.sh`: `ipq807x_xiaomi_ax3600` | Target is listed upstream |
| Recovery web UI | `failsafe/failsafe.c`, `failsafe/modules/*`, generated fsdata | Existing framework |
| NAND information | `failsafe/modules/sysinfo.c` | Reports detected NAND geometry and SMEM partition entries |
| Partition backup | `failsafe/modules/backup.c` | Supports SMEM partitions and raw NAND reads |
| ART upload | `board/qca/arm/common/failsafe.c` | Validates against `0:ART`, then writes it |
| CDT upload | same | Validates `0:CDT`, then writes `0:CDT` and optional `0:CDT_1` |
| U-Boot upload | same | Validates ELF against `0:APPSBL`, then writes `0:APPSBL` and optional `0:APPSBL_1` |
| Partition table image | same + `failsafe/modules/mibib.c` | MIBIB path exists; MIBIB reload handler is gated to 9008 mode |
| Whole NAND image | same | NAND SIMG path erases and writes NAND from offset zero |
| RAM recovery boot | `failsafe/failsafe.c`, `board/qca/arm/common/failsafe.c` | FIT initramfs is loaded and passed to bootm without a deliberate flash write |
| Firmware upload | same | Existing UBI and other supported firmware paths |

The current UI registers upload pages for firmware, ART, CDT, U-Boot, MIBIB,
partition table, single-image and initramfs flows. The backup page is already
present in the web UI.

## AX3600-specific hardening required

The presence of generic handlers is not proof that every write target is safe
on every AX3600 board revision or firmware layout. The following issues must
be resolved before enabling destructive actions in an AX3600 release:

1. **ART**: current validation checks the `0:ART` partition size and rejects
   known non-ART image types, but does not require a verified device-specific
   ART backup before writing.
2. **CDT**: current validation checks `0:CDT`; the write path may also write
   `0:CDT_1`. The secondary partition's existence and capacity need explicit
   validation.
3. **U-Boot**: current validation checks `0:APPSBL`; the write path may also
   write `0:APPSBL_1`. Both targets must be checked independently.
4. **MIBIB**: current MIBIB validation and update logic must be checked against
   the actual AX3600 NAND geometry, bad-block handling and boot ROM expectations.
5. **Whole NAND image**: current SIMG handling performs a whole-chip erase and
   write. A file that merely passes the generic NAND image header check is not
   sufficient proof that it is an AX3600 image. This action must remain blocked
   until an AX3600-specific image profile and exact size/layout checks exist.
6. **Backup**: verify that the detected SMEM table exposes the real ART entry
   and that the backup reader returns the full partition, including the expected
   raw NAND/bad-block semantics. A backup must be exported and hashed before
   any calibration-data write is enabled.
7. **RAM boot**: retain a strictly RAM-only FIT initramfs path. It must not call
   NAND erase/write helpers.

## Required target-device evidence

Collect these read-only outputs from the AX3600 running its current QWRT build:

```sh
cat /proc/mtd
cat /proc/cmdline
dmesg | grep -i nand
fw_printenv
```

Before sharing `fw_printenv`, redact MAC addresses, serial numbers, passwords,
keys, tokens and any other private values. Do not redact partition names,
offsets, sizes, boot-slot indicators or non-secret boot configuration values.

Also export a full backup of the relevant flash partitions using a known-good
method before any write testing. The Linux `/proc/mtd` map is useful evidence,
but it is not by itself proof of the U-Boot SMEM/MIBIB map.

## Release policy

- Baseline build artifacts are compile-test outputs only.
- No U-Boot binary is published as a flashable release until AX3600-specific
  partition validation and recovery tests are complete.
- ART, CDT, MIBIB, U-Boot and whole-chip NAND write paths remain unapproved
  until the corresponding checks above are implemented and verified.
- Every destructive page must display the detected target, partition, size,
  image type and backup status before accepting confirmation.
