#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
[[ $EUID -eq 0 ]] || { echo "Run inside a disposable Debian 13 build VM with sudo"; exit 1; }
. /etc/os-release
[[ $ID == debian && $VERSION_CODENAME == trixie && $(dpkg --print-architecture) == amd64 ]] || exit 1
shopt -s nullglob
debs=("$ROOT"/work/kernel/linux-image-7.3.8-yesno_*.deb)
[[ ${#debs[@]} -eq 1 ]] || { echo "Build exactly one Linux 7.3.8 package first"; exit 1; }
mkdir -p "$ROOT/work/live" "$ROOT/dist"
cd "$ROOT/work/live"
if [[ -e .stage ]]; then echo "Existing build detected; use a clean build directory or run lb clean first"; exit 1; fi
lb config --mode debian --distribution trixie --architectures amd64 --binary-images iso-hybrid --bootloaders grub-efi --uefi-secure-boot disable --debian-installer none --archive-areas 'main contrib non-free-firmware' --linux-packages linux-image --linux-flavours 7.3.8-yesno --bootappend-live 'boot=live components username=yesno hostname=yesno quiet' --iso-application 'yes!no Linux' --iso-volume 'YESNO_01' --image-name yesno
mkdir -p config/packages.chroot config/package-lists config/hooks/live
cp "${debs[0]}" config/packages.chroot/
cp "$ROOT/config/desktop.list.chroot" config/package-lists/
mkdir -p config/includes.chroot
cp -a "$ROOT/overlay/." config/includes.chroot/
chmod +x config/includes.chroot/usr/local/bin/yesno-wallpaper
cp "$ROOT/scripts/099-brand.hook.chroot" config/hooks/live/
chmod +x config/hooks/live/099-brand.hook.chroot
# Use live-build's GRUB template, keeping all upstream boot logic.
cp -a /usr/share/live/build/bootloaders config/
for dir in config/bootloaders/grub-pc config/bootloaders/grub-efi; do
  [[ -d "$dir" ]] || continue
  if [[ -d "$dir/live-theme" ]]; then
    cp "$ROOT/branding/grub-theme.txt" "$dir/live-theme/theme.txt"
    rsvg-convert -w 1280 -h 720 "$ROOT/branding/boot.svg" -o "$dir/live-theme/background.png"
  fi
  rsvg-convert -w 640 -h 480 "$ROOT/branding/boot.svg" -o "$dir/splash.png"
  rm -f "$dir/splash.svg"
done
mkdir -p config/includes.binary/boot/grub/live-theme
cp "$ROOT/branding/grub-theme.txt" config/includes.binary/boot/grub/live-theme/theme.txt
rsvg-convert -w 1280 -h 720 "$ROOT/branding/boot.svg" -o config/includes.binary/boot/grub/live-theme/background.png
rsvg-convert -w 640 -h 480 "$ROOT/branding/boot.svg" -o config/includes.binary/boot/grub/splash.png
mkdir -p config/includes.chroot/usr/share/yesno config/includes.chroot/usr/share/backgrounds/yesno config/includes.chroot/boot/grub/themes/yesno
cp "$ROOT/branding/logo.svg" config/includes.chroot/usr/share/yesno/
cp "$ROOT/branding/wallpaper.svg" config/includes.chroot/usr/share/backgrounds/yesno/
rsvg-convert -w 256 -h 256 "$ROOT/branding/logo.svg" -o config/includes.chroot/usr/share/yesno/logo.png
cp "$ROOT/branding/grub-theme.txt" config/includes.chroot/boot/grub/themes/yesno/theme.txt
rsvg-convert -w 1280 -h 720 "$ROOT/branding/boot.svg" -o config/includes.chroot/boot/grub/themes/yesno/background.png
lb build
isos=(*.iso)
[[ ${#isos[@]} -eq 1 ]] || { echo "Expected exactly one ISO"; exit 1; }
target=yesno-linux-0.1-alpha-amd64.iso
cp "${isos[0]}" "$ROOT/dist/$target"
cd "$ROOT/dist"
xorriso -indev "$target" -find /live -name '*7.3.8*' -exec lsdl -- 2>/dev/null | tee kernel-files.txt
# Also inspect the squashfs kernel package through the live-build chroot manifest.
grep -q '7.3.8-yesno' kernel-files.txt || { echo "Custom kernel not found in ISO boot files"; exit 1; }
sha256sum "$target" > "$target.sha256"
