# TerminalOS build project

This repository builds **TerminalOS.iso** (Debian 12, terminal-first, Blender 3.6 LTS,
Firefox ESR, custom `internet` Wi-Fi manager) on GitHub's servers. You need no Linux
machine and no Docker of your own.

## Build it

1. Create a free GitHub account and a **new public repository** (public is required:
   private repositories on the free plan only get 500 MB of artifact storage, and the
   ISO is bigger than that).
2. Upload **all** files and folders of this project to it, keeping the folder layout
   (`.github`, `overlay`, `build.sh`, `smoke-test.sh`, `README-ISO.txt`, ...).
   In the repo page: **Add file → Upload files**, then drag the *contents* of the
   unzipped folder in. Check that `.github/workflows/build.yml` appears in the file list.
3. Open the **Actions** tab, choose **Build TerminalOS ISO**, press **Run workflow**.
   The build takes roughly 20-40 minutes.
4. When it turns green, open the run and download the **TerminalOS** artifact at the
   bottom of the page. Unzip it: you get `TerminalOS.iso`, `SHA256SUMS.txt`, `README.txt`.
5. Flash the ISO with Balena Etcher or Rufus and boot from the USB stick.

If the run is red, open it, download the **build-log** artifact (or click the failed
step) and send me the last ~50 lines.

## Notes

- UEFI boots through GRUB; Legacy BIOS boots through syslinux (the standard setup
  live-build produces for hybrid ISOs).
- Secure Boot must be disabled on the target PC.
- Blender is downloaded from download.blender.org during the build (Debian 12 only
  ships 3.4) and verified against Blender's published checksum.
- The "Boot smoke test" step starts the finished system in QEMU and checks that it
  reaches a login prompt. It is informational and does not fail the build.
- Keyboard/locale/timezone can be changed with the `TERMINALOS_KEYBOARD`,
  `TERMINALOS_LOCALE` and `TERMINALOS_TIMEZONE` variables in `build.sh`.

## Run the build yourself (optional, needs Docker on Linux)

    docker run --rm --privileged -v "$PWD":/work -w /work debian:bookworm bash build.sh

The result appears in `out/`.
