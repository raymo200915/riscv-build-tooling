#!/usr/bin/env bash
set -euo pipefail

# allow overrides
: "${RISCV64_CROSS_COMPILE:=riscv64-unknown-linux-gnu-}"

CC=${RISCV64_CROSS_COMPILE}gcc
GDB=${RISCV64_CROSS_COMPILE}gdb
LD=${RISCV64_CROSS_COMPILE}ld

# ---------- GCC ----------
tc_machine="$($CC -dumpmachine 2>/dev/null || echo "unknown")"
tc_gcc_ver="$($CC -dumpfullversion 2>/dev/null || $CC -dumpversion 2>/dev/null || echo "unknown")"

# ---------- sysroot & Linux headers ----------
SYSROOT="$($CC --print-sysroot)"
version_h="$SYSROOT/usr/include/linux/version.h"

kernel_headers="unknown"
if [[ -f "$version_h" ]]; then
    v=$(awk '/LINUX_VERSION_CODE/ {print $3}' "$version_h")
    if [[ -n "${v:-}" ]]; then
        major=$(( (v >> 16) & 255 ))
        minor=$(( (v >> 8)  & 255 ))
        patch=$((  v        & 255 ))
        kernel_headers="${major}.${minor}.${patch}"
    fi
fi

# ---------- C library (via GCC) ----------
libc_kind="unknown"
libc_ver="unknown"
real_libc="unknown"

# let gcc tell which libc.so is inuse by default (Maybe it is a GNU ld script)
libc_so="$($CC -print-file-name=libc.so 2>/dev/null || echo libc.so)"

if [[ -f "$libc_so" && "$libc_so" != "libc.so" ]]; then
    # is it a GNU ld script?
    if head -n1 "$libc_so" | grep -q "GNU ld script"; then
        # parse path of libc.so.6 from the script
        rel_libc=$(grep -o "/[^ )]*libc.so.6" "$libc_so" | head -n1 || true)
        if [[ -n "$rel_libc" ]]; then
            real_libc="$SYSROOT$rel_libc"
        fi
    else
        real_libc="$libc_so"
    fi

    if [[ -f "$real_libc" ]]; then
        # use strings ti pick the version of GLIBC_
        glibc_ver=$(strings "$real_libc" 2>/dev/null \
            | grep -o 'GLIBC_[0-9.]*' \
            | sort -V \
            | tail -n1 || true)

        if [[ -n "$glibc_ver" ]]; then
            libc_kind="glibc"
            libc_ver="$glibc_ver"
        fi
    fi
fi

# ---------- GDB ----------
if command -v "$GDB" >/dev/null 2>&1; then
    gdb_ver="$($GDB --version | head -n1)"
else
    gdb_ver="not found"
fi

# ---------- binutils (ld version represents binutils version) ----------
if command -v "$LD" >/dev/null 2>&1; then
    binutils_ver="$($LD --version | head -n1)"
else
    binutils_ver="not found"
fi

# ---------- outputs ----------
echo "=================================================="
printf "Toolchain prefix : %s\n"  "$RISCV64_CROSS_COMPILE"
printf "Target triple    : %s\n"  "$tc_machine"
printf "GCC version      : %s\n"  "$tc_gcc_ver"
printf "GDB version      : %s\n"  "$gdb_ver"
printf "Binutils (ld)    : %s\n"  "$binutils_ver"
printf "Linux headers    : %s\n"  "$kernel_headers"
printf "C library        : %s\n" "$libc_kind"
printf "C library ver    : %s\n" "$libc_ver"
printf "C library path   : %s\n" "${real_libc:-$libc_so}"
echo "Sysroot          : $SYSROOT"
echo "=================================================="

