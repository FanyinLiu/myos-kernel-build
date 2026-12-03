#!/usr/bin/env bash
# Fail closed if the YAL-AL00 device tree is repurposed for the wrong touch stack.
#
# YAL-AL00 uses SPI huawei_thp (synaptics_thp), not the I2C ts_kit framework.
# The old 0001 patch put "yale" values into the Kirin 980 FPGA stub and the
# shared chip DTS; both files are wrong for the real device. Keep this gate in
# CI so a build cannot silently regress to that structure.
set -euo pipefail

SRC="${1:?usage: check-touch-structure.sh <Code_Opensource>}"
DTS="$SRC/kernel/arch/arm64/boot/dts/auto-generate"
YAL="$DTS/overlay/kirin980/YAL_AL00_VA_overlay.dts"
CHIP="$DTS/config/kirin980/kirin980_chip_cs_config.dts"
FPGA="$DTS/config/kirin980/kirin980_fpga_touchscreen.dtsi"
DEFCONFIG="$SRC/kernel/arch/arm64/configs/merge_kirin980_defconfig"

fail=0
need() {
  if grep -Eq "$1" "$2"; then
    echo "ok: $3"
  else
    echo "FAIL: $3" >&2
    fail=1
  fi
}
deny() {
  if grep -Eq "$1" "$2"; then
    echo "FAIL: $3" >&2
    fail=1
  else
    echo "ok: $3"
  fi
}

need 'compatible[[:space:]]*=[[:space:]]*"huawei,thp"' "$YAL" "YAL touch is huawei,thp"
need 'spi@fff2a000' "$YAL" "YAL THP is on spi@fff2a000"
need '^CONFIG_HUAWEI_THP=y$' "$DEFCONFIG" "THP driver is enabled"
need '^CONFIG_HUAWEI_THP_SYNAPTICS=y$' "$DEFCONFIG" "Synaptics THP is enabled"
deny '^CONFIG_HUAWEI_TS_KIT=y$' "$DEFCONFIG" "legacy ts_kit is disabled"
deny 'product[[:space:]]*=[[:space:]]*"yale"' "$FPGA" "FPGA stub is not repurposed for YAL"
deny 'product[[:space:]]*=[[:space:]]*"yale"' "$CHIP" "shared SoC DTS is not polluted with YAL values"

exit "$fail"
