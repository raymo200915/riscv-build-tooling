# RISC-V build tooling

## read\_toolchian\_info.sh

A script to fetch toolchain information and versions about GCC, GDB, Binutils,
Linux headers,libc and sysroot

Buildroot might need this information to override its default config.

Usage:

```
RISCV64_CROSS_COMPILE=<toolchain_prefix>- ./read_toolchain_info.sh
```

For example:

```
RISCV64_CROSS_COMPILE=riscv64-unknown-linux-gnu- ./read_toolchain_info.sh
```

Example output:

```
==================================================
Toolchain prefix : riscv64-unknown-linux-gnu-
Target triple    : riscv64-unknown-linux-gnu
GCC version      : 12.2.0
GDB version      : GNU gdb (GDB) 12.1
Binutils (ld)    : GNU ld (GNU Binutils) 2.40.0.20230214
Linux headers    : 5.10.5
C library        : glibc
C library ver    : GLIBC_2.36
C library path   : /path/to/libc
Sysroot          : /path/to/sysroot
==================================================

```
