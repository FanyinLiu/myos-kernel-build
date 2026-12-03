# MyOS kernel for Honor 20 (YAL-AL00 / kirin980)

Source of truth for the MyOS kernel build. The Huawei source tarball is
**not** committed here — CI downloads it from Huawei's open-source site at
build time, then applies the patches in `patches/`.

- Base: `Yale-AL00A-TL00-L21-AL10PIE` (EMUI 9.1.0 / Android 9 / Linux 4.9.148)
- Toolchain: `aarch64-linux-gnu-` (GCC from Ubuntu runner)
- Config: `merge_kirin980_defconfig`
- Output: `Image.gz` + device trees

## Patches

`0002-soften-werror.patch` and `0003-tzdriver-python2.patch` are build-only
fixes for GCC 9 / Python 3. The device tree is **not** patched: YAL-AL00
uses the in-tree `huawei,thp` SPI touch node in
`YAL_AL00_VA_overlay.dts`, and `CONFIG_HUAWEI_THP=y` is already in the
defconfig. `scripts/check-touch-structure.sh` fails the build if the old
`ts_kit`/FPGA override is reintroduced.
