# Debian

Development VM. Living notes for this image — extend as packages and fixes pile up.

- Image: `debian-13.5.0-arm64-netinst.iso` (Debian 13 "trixie", arm64)
- Boot: `qvm debian` (headless) · SSH: `ssh debian` (port 2222)

## Base setup

```bash
sudo apt update
sudo apt install -y openssh-server git
sudo systemctl enable --now ssh
```

Git commit signing is part of the key setup — see [`../yubikey.md`](../yubikey.md).

## Packages

_dev toolchain — to fill in (rust, …)_

## Known issues

### systemd ssh-generator VSOCK warning at boot

systemd tries to bind an SSH listener over AF_VSOCK, which this QEMU setup
doesn't expose, so it logs a harmless failure. Disable the auto-binding in
`/etc/default/grub`:

```
GRUB_CMDLINE_LINUX_DEFAULT="quiet systemd.ssh_auto=no"
```

```bash
sudo update-grub && sudo reboot
```
