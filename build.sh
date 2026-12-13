#!/usr/bin/env bash
# Builds TerminalOS.iso with Debian live-build.
#
# Meant to run as root inside a Debian 12 container, e.g.:
#   docker run --rm --privileged -v "$PWD":/work -w /work debian:bookworm bash build.sh
# (the GitHub Actions workflow in this repo does exactly that).
#
# Optional settings (environment variables):
#   TERMINALOS_KEYBOARD   keyboard layout   (default: us)
#   TERMINALOS_LOCALE     system locale     (default: en_US.UTF-8)
#   TERMINALOS_TIMEZONE   time zone         (default: UTC)

set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

ROOT="$PWD"
OUT="$ROOT/out"
KEYBOARD="${TERMINALOS_KEYBOARD:-us}"
LOCALE="${TERMINALOS_LOCALE:-en_US.UTF-8}"
TIMEZONE="${TERMINALOS_TIMEZONE:-UTC}"

if [ "$(id -u)" -ne 0 ]; then
    echo "build.sh must run as root (use the Docker command in README.md)." >&2
    exit 1
fi

mkdir -p "$OUT"

echo "=== Installing build tools ==="
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y \
    live-build debootstrap xorriso squashfs-tools \
    syslinux syslinux-common isolinux syslinux-utils \
    grub-efi-amd64-bin grub-pc-bin grub-common \
    mtools dosfstools rsync cpio file curl ca-certificates \
    debian-archive-keyring procps kmod

echo "=== Configuring live-build ==="
rm -rf "$ROOT/build"
mkdir -p "$ROOT/build"
cd "$ROOT/build"

# BIOS boots through syslinux (isolinux), UEFI boots through GRUB.
lb config noauto \
    --distribution bookworm \
    --architectures amd64 \
    --binary-images iso-hybrid \
    --bootloaders "syslinux,grub-efi" \
    --debian-installer none \
    --memtest none \
    --archive-areas "main contrib non-free non-free-firmware" \
    --security true \
    --updates true \
    --apt-indices false \
    --apt-recommends false \
    --chroot-squashfs-compression-type xz \
    --iso-application "TerminalOS" \
    --iso-publisher "TerminalOS" \
    --iso-volume "TERMINALOS" \
    --bootappend-live "boot=live components quiet username=user hostname=terminalos locales=${LOCALE} keyboard-layouts=${KEYBOARD} timezone=${TIMEZONE} persistence"

echo "=== Applying TerminalOS overlay ==="
cp -a "$ROOT/overlay/." config/
chmod +x config/hooks/live/* || true

echo "=== Building (this takes a while) ==="
lb build

echo "=== Collecting results ==="
ISO="$(ls -1 ./*.iso | head -n1)"
if [ -z "$ISO" ]; then
    echo "ERROR: live-build finished but no ISO was produced." >&2
    exit 1
fi

if [ -f binary/live/filesystem.squashfs ]; then
    echo "Root filesystem (squashfs, xz):"
    du -h binary/live/filesystem.squashfs
fi

mv "$ISO" "$OUT/TerminalOS.iso"
cp "$ROOT/README-ISO.txt" "$OUT/README.txt"

cd "$OUT"
sha256sum TerminalOS.iso > SHA256SUMS.txt

echo "=== ISO boot records ==="
xorriso -indev TerminalOS.iso -report_el_torito plain 2>/dev/null || true
if xorriso -indev TerminalOS.iso -report_el_torito plain 2>/dev/null | grep -qi "UEFI"; then
    echo "OK: UEFI boot image present"
else
    echo "WARNING: no UEFI boot image reported"
fi
if xorriso -indev TerminalOS.iso -report_el_torito plain 2>/dev/null | grep -qi "BIOS"; then
    echo "OK: BIOS boot image present"
else
    echo "WARNING: no BIOS boot image reported"
fi

ls -lh "$OUT"
cat SHA256SUMS.txt
echo "=== Done ==="
