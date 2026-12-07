#!/usr/bin/env bash
set -euo pipefail
. /etc/os-release
[[ $ID == debian && $VERSION_CODENAME == trixie && $(dpkg --print-architecture) == amd64 ]] || { echo "Use a Debian 13 amd64 build VM/container"; exit 1; }
sudo apt-get update
sudo apt-get install -y build-essential bc bison flex libssl-dev libelf-dev libdw-dev libncurses-dev dwarves cpio rsync fakeroot dpkg-dev debhelper kmod zstd xz-utils curl gnupg ca-certificates linux-image-amd64 live-build debootstrap squashfs-tools xorriso grub-efi-amd64-bin grub-pc-bin mtools dosfstools librsvg2-bin fonts-dejavu-core initramfs-tools python3
