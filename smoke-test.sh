#!/usr/bin/env bash
# Boots the finished ISO's kernel in QEMU (serial console) and checks that the
# system reaches a login prompt. This tests the live system itself, not the
# BIOS/UEFI boot menus.
set -uo pipefail

ISO="${1:-out/TerminalOS.iso}"
WORK="$(mktemp -d)"
LOG="$WORK/serial.log"

mkdir -p "$WORK/iso"
sudo mount -o loop,ro "$ISO" "$WORK/iso" || { echo "Could not mount $ISO"; exit 1; }
KERNEL="$(ls "$WORK"/iso/live/vmlinuz* 2>/dev/null | head -n1)"
INITRD="$(ls "$WORK"/iso/live/initrd.img* 2>/dev/null | head -n1)"
if [ -z "$KERNEL" ] || [ -z "$INITRD" ]; then
    echo "Kernel or initrd not found in ISO:"
    ls -l "$WORK"/iso/live || true
    sudo umount "$WORK/iso"
    exit 1
fi
cp "$KERNEL" "$WORK/vmlinuz"
cp "$INITRD" "$WORK/initrd"
sudo umount "$WORK/iso"

qemu-system-x86_64 \
    -machine pc,accel=kvm:tcg -m 2048 -smp 2 \
    -display none -monitor none -serial "file:$LOG" \
    -kernel "$WORK/vmlinuz" -initrd "$WORK/initrd" \
    -append "boot=live components username=user hostname=terminalos console=ttyS0,115200" \
    -drive "file=$ISO,media=cdrom,readonly=on" &
QEMU_PID=$!

FOUND=1
for _ in $(seq 1 120); do
    if grep -qi "terminalos login:" "$LOG" 2>/dev/null; then
        FOUND=0
        break
    fi
    kill -0 "$QEMU_PID" 2>/dev/null || break
    sleep 5
done

kill "$QEMU_PID" 2>/dev/null || true
wait "$QEMU_PID" 2>/dev/null || true

echo "---- last lines of serial console ----"
tail -n 40 "$LOG" || true
echo "--------------------------------------"
if [ "$FOUND" -eq 0 ]; then
    echo "SMOKE TEST PASSED: system booted to a login prompt."
else
    echo "SMOKE TEST FAILED: no login prompt seen."
fi
exit "$FOUND"
