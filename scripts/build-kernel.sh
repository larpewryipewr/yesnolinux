#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$PWD
VERSION=7.3.8
REL=$VERSION-yesno
KEY=647F28654894E3BD457199BE38DBBDC86092693E
BASE=https://cdn.kernel.org/pub/linux/kernel/v7.x
mkdir -p work/kernel
cd work/kernel
if compgen -G "linux-image-$REL"_*.deb >/dev/null; then echo "Kernel already built; remove work/kernel manually to rebuild"; exit 0; fi
curl --fail --location --retry 3 "$BASE/linux-$VERSION.tar.xz" -o "linux-$VERSION.tar.xz"
curl --fail --location --retry 3 "$BASE/linux-$VERSION.tar.sign" -o "linux-$VERSION.tar.sign"
export GNUPGHOME="$PWD/gnupg"
install -d -m 700 "$GNUPGHOME"
gpg --batch --keyserver hkps://keyserver.ubuntu.com --recv-keys "$KEY"
gpg --batch --export "$KEY" > trusted.gpg
xz -dc "linux-$VERSION.tar.xz" | gpgv --keyring "$PWD/trusted.gpg" "linux-$VERSION.tar.sign" -
tar -xf "linux-$VERSION.tar.xz"
cd "linux-$VERSION"
CONFIG=$(find /boot -maxdepth 1 -name 'config-*-amd64' -type f | sort -V | tail -1)
[[ -n "$CONFIG" ]] || { echo "Missing Debian reference kernel config"; exit 1; }
cp "$CONFIG" .config
scripts/config --set-str LOCALVERSION "" --disable LOCALVERSION_AUTO --set-str SYSTEM_TRUSTED_KEYS "" --set-str SYSTEM_REVOCATION_KEYS "" --disable DEBUG_INFO --enable DEBUG_INFO_NONE --disable DEBUG_INFO_BTF --disable MODULE_SIG --disable MODULE_SIG_FORCE
scripts/config --enable BLK_DEV_INITRD --enable DEVTMPFS --enable DEVTMPFS_MOUNT --enable EFI --enable EFI_STUB --enable SQUASHFS --enable SQUASHFS_XZ --enable OVERLAY_FS --enable ISO9660_FS
make olddefconfig
make -j"${JOBS:-$(nproc)}" LOCALVERSION=-yesno KDEB_PKGVERSION=7.3.8-1 bindeb-pkg
ls ../linux-image-"$REL"_*.deb
