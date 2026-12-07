# yes!no Linux 0.1 Alpha

An experimental Debian 13 (trixie) based x86-64 live distribution with Linux 7.3.8, a minimal Xfce desktop, Firefox ESR, Calamares and branded GRUB.

**Status:** source/build configuration; not yet a tested ISO. UEFI only for this alpha; Secure Boot is not supported with the unsigned custom kernel. Use a disposable virtual machine, not your main computer.

## Build

Use a clean Debian 13 amd64 VM with internet access, at least 8 GB RAM and 60 GB free disk space. As a normal user run `bash scripts/dependencies.sh`, then `bash scripts/build-kernel.sh` and `sudo bash scripts/build-iso.sh`. The ISO and SHA256 checksum will be in `dist/`. Alternatively use the manual GitHub Actions workflow if available.

The build checks the kernel signature against the pinned upstream signing key, builds a Debian kernel package and includes it in the live image. The Debian repositories supply the userland and security updates; the custom kernel needs its own future updates. The live installer uses Debian's Calamares integration. Test live boot, installer, reboot, kernel version and networking in a VM before distributing.

## Русский

Экспериментальный дистрибутив на Debian 13: Xfce без лишних приложений, Firefox ESR, Calamares, графическое меню GRUB и ядро Linux 7.3.8. Сборка не заменяет проверку загрузки и установки. Не устанавливайте альфа-версию на основной компьютер. Инструкции: `docs/TESTING.md`.

## Licensing

A license for original build scripts has not yet been selected. Linux and packages retain their upstream licenses. Before distributing an ISO, provide corresponding source as required by those licenses. The project logo is based on the artwork supplied by the project owner.
