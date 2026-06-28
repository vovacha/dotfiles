# QEMU

ARM64 Linux VMs on Apple Silicon via QEMU/HVF, driven by the `qvm` launcher
(`fish/functions/qvm.fish`).

## Structure

```
~/qemu/
  iso/
    debian-13.5.0-arm64-netinst.iso
    kali-linux-2026.2-installer-arm64.iso
  vms/
    debian/{disk.qcow2,efi-vars.fd,vm.fish}
    kali/{disk.qcow2,efi-vars.fd,vm.fish}
```

## Provisioning

Create the disk and drop in the config, then boot it.

```fish
mkdir -p ~/qemu/vms/debian
cp ~/src/dotfiles/qemu/vms/debian.vm.fish ~/qemu/vms/debian/vm.fish
qemu-img create -f qcow2 ~/qemu/vms/debian/disk.qcow2 80G
```

## Run

```fish
qvm debian --install ~/qemu/iso/debian-13.5.0-arm64-netinst.iso  # install
qvm debian                                                       # headless
qvm kali --gui                                                   # GUI
qvm kali --mem 8G --cpus 6 --port 2223 --gui                     # overrides
```

CLI flags override `vm.fish`. After install, boot without `--install` or the
installer runs again. Use ARM64/aarch64 ISOs.

| `vm.fish` var | Flag | Default |
|---------------|------|---------|
| `qvm_mem` | `--mem` | `4G` |
| `qvm_cpus` | `--cpus` | `4` |
| `qvm_ssh_port` | `--port` | `2222` |
| `qvm_gui` | `--gui` / `--headless` | `0` |
| `qvm_display` | — | `cocoa,show-cursor=on` |
| `qvm_extra_args` | — | — |

`qvm` also reads `QEMU_BIN`, `QEMU_VM_DIR`, `QEMU_SHARE` from the environment
(see `fish/conf.d/qemu-env.fish.example`).

Per-image guest setup and known issues: [`debian.md`](debian.md), [`kali.md`](kali.md).
