# CarlinhoOS

CarlinhoOS is a Debian Live system designed to boot from a USB drive. Its live-image layout follows the same broad approach used by MiniOS: a Linux kernel, a compressed read-only root filesystem, and optional writable persistence. The images are built with Debian `live-build`; this project does not include or redistribute MiniOS build scripts.

There are exactly two editions, both with the same simple Xfce desktop:

| Edition | Includes |
| --- | --- |
| **Carlinho Golden** | Everyday desktop, Firefox ESR, file manager, text editor, terminal, and network tools |
| **Carlinho Diamond** | Golden plus Geany, Git, C/C++ build tools, CMake, GDB, Python, and Node.js |

Firefox ESR opens DuckDuckGo by default and uses it as the default search engine. The live session uses Portuguese (Brazil) and the Brazilian keyboard layout. Both editions target 64-bit x86 PCs and include firmware packages for common hardware.

## Build

Build on Debian or Ubuntu with root privileges, internet access, and about 20 GB of free space. Install `live-build`, `debootstrap`, `squashfs-tools`, `xorriso`, `mtools`, `syslinux-common`, `isolinux`, `grub-pc-bin`, `grub-efi-amd64-bin`, and QEMU.

```sh
sudo make golden
sudo make diamond
```

The hybrid ISO images and SHA-256 files are written to `build/golden/` and `build/diamond/`. `sudo make` builds both editions. GitHub Actions builds and boots both images in QEMU on pushes and pull requests; a `v*` tag publishes both images as a release.

## Run from USB

Write the ISO to a USB drive with a USB imaging tool such as Rufus or balenaEtcher, then select that drive in the computer's boot menu. Writing an image erases the selected USB drive; verify the target carefully. The image supports BIOS and UEFI boot.

The live system runs without installing to the computer's internal disk. Changes are temporary by default. To keep them between boots, create an ext4 persistence partition on the USB drive, label it `CARLINHO`, and put `/ union` in a file named `persistence.conf` at that partition's root.

To try an image in QEMU:

```sh
qemu-system-x86_64 -m 2048 -cdrom build/golden/CarlinhoOS-golden-amd64.iso
```

## Relationship to MiniOS

MiniOS was the reference for the live-USB approach and compressed live filesystem. CarlinhoOS is an independent Debian Live configuration and is not an official MiniOS edition or affiliated with the MiniOS project. It uses Debian's live-build tools and packages, each under their respective licenses.
