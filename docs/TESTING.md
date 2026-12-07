# Alpha validation checklist

Use only a disposable VM and a new virtual disk. Disable Secure Boot in the VM because the custom kernel is unsigned. UEFI only for now.

- Verify the ISO SHA256 and mount it as virtual optical media.
- Confirm the GRUB menu and graphical theme load and that the live system reaches Xfce.
- In the live terminal run `uname -r` and check for `7.3.8-yesno`.
- Check Firefox ESR, audio, network, display resolution, and file manager.
- Start Calamares from the applications menu. Review every proposed partition change; use only the empty virtual disk.
- After installation, detach the ISO and reboot into the installed system. Verify GRUB theme, login, kernel release, normal user privileges and APT update.
- Report failures with build logs and VM configuration. No physical hardware, BIOS mode or Secure Boot support is claimed.
- Publish source and license notices before distributing the ISO. Custom kernel updates must be rebuilt from newer verified upstream releases; Debian userland updates do not update this kernel.
