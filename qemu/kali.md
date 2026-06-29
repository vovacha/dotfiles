# Kali

Living notes for this image — extend as packages and fixes pile up.

- Image: `kali-linux-2026.2-installer-arm64.iso` (arm64)
- Boot: `qvm kali --gui` · SSH: `ssh kali` (port 2223)

## Display resolution

```bash
sudo sed -i 's/\(GRUB_CMDLINE_LINUX_DEFAULT="[^"]*\)"/\1 video=Virtual-1:3400x2000"/' /etc/default/grub
sudo update-grub
sudo reboot
```

## Packages

_to fill in_

## Known issues

_none yet_
