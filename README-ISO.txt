TERMINALOS
==========

A terminal-first live Linux system (Debian 12 "Bookworm", 64-bit) with
Blender 3.6 LTS and Firefox ESR preinstalled.

BOOTING
-------
1. Write TerminalOS.iso to a USB stick:
   - Balena Etcher: select the ISO, select the USB drive, Flash.
   - Rufus: select the ISO. If Rufus asks, choose "DD Image mode".
2. Plug the USB stick into the computer and open its one-time boot menu
   (usually F12, F11, F10, F9, Esc or Del at power-on).
3. Pick the USB stick. UEFI and Legacy BIOS are both supported.
   Secure Boot must be OFF (the boot loader is not signed for it).

It also boots in VirtualBox, VMware and QEMU (give it 2 GB+ RAM).

USING IT
--------
The system logs in automatically as 'user' (sudo password: live) and shows
the TerminalOS welcome screen. Type 'help' for the command list.

  internet   Wi-Fi manager: pick 1-5, LEFT/RIGHT = pages, ENTER = rescan,
             Q = quit. Wired connections work automatically.
  blender    Opens Blender in its own graphical session.
  firefox    Opens Firefox (also 'web' or 'browser').
             Close the app to return to the terminal.
  poweroff / reboot

The system runs from RAM/USB and is read-only: changes are lost at reboot
unless you set up persistence (below).

OPTIONAL PERSISTENCE
--------------------
Create an ext4 partition on the USB stick (in the free space after the ISO
data, using GParted or similar) with the label  persistence , mount it and
create a file named persistence.conf in it containing the single line:

  / union

Boot TerminalOS again; files and installed packages are now kept.

DEFAULT SETTINGS
----------------
Keyboard layout US, locale en_US.UTF-8, time zone UTC. Change the layout
after boot with:  sudo dpkg-reconfigure keyboard-configuration
