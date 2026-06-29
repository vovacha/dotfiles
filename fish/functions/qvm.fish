function qvm --description "Run an ARM64 Linux VM via QEMU/HVF"
    argparse -n qvm \
        'h/help' \
        'g/gui' \
        'headless' \
        'i/install=' \
        'm/mem=' \
        'c/cpus=' \
        'p/port=' \
        -- $argv
    or return 2

    if set -q _flag_help
        echo "Usage:"
        echo "  qvm VM_NAME"
        echo "  qvm VM_NAME --gui"
        echo "  qvm VM_NAME --headless"
        echo "  qvm VM_NAME --install /path/to/installer.iso --gui"
        echo ""
        echo "Examples:"
        echo "  qvm debian"
        echo "  qvm kali --gui"
        echo "  qvm kali --install ~/qemu/iso/kali-linux-arm64.iso --gui"
        return 0
    end

    if test (count $argv) -ne 1
        echo "Usage: qvm VM_NAME [--gui|--headless] [--install ISO] [--mem 8G] [--cpus 8] [--port 2222]"
        return 2
    end

    if set -q _flag_gui; and set -q _flag_headless
        echo "Use either --gui or --headless, not both."
        return 2
    end

    set -l name $argv[1]

    set -l qemu (command -v qemu-system-aarch64 2>/dev/null)
    set -q QEMU_BIN[1]; and set qemu $QEMU_BIN[1]

    if not set -q qemu[1]; or not test -x "$qemu"
        echo "QEMU not found. Try: brew install qemu"
        return 1
    end

    set -l base_dir "$HOME/qemu"
    set -q QEMU_VM_DIR[1]; and set base_dir $QEMU_VM_DIR[1]

    set -l vm_dir "$base_dir/vms/$name"
    set -l config "$vm_dir/vm.fish"

    # Defaults. vm.fish may override these.
    set -l qvm_title $name
    set -l qvm_disk "$vm_dir/disk.qcow2"
    set -l qvm_efi_vars "$vm_dir/efi-vars.fd"
    set -l qvm_mem 4G
    set -l qvm_cpus 4
    set -l qvm_ssh_port 2222
    set -l qvm_gui 0
    set -l qvm_display "cocoa,show-cursor=on"
    set -l qvm_net_addr 0x1
    set -l qvm_disk_addr 0x4
    set -l qvm_extra_args

    if test -f "$config"
        source "$config"
    else
        echo "VM config not found: $config"
        return 1
    end

    # CLI overrides config.
    set -q _flag_mem[1]; and set qvm_mem $_flag_mem[1]
    set -q _flag_cpus[1]; and set qvm_cpus $_flag_cpus[1]
    set -q _flag_port[1]; and set qvm_ssh_port $_flag_port[1]
    set -q _flag_gui; and set qvm_gui 1
    set -q _flag_headless; and set qvm_gui 0

    set -l qemu_share (dirname (dirname "$qemu"))/share/qemu
    set -q QEMU_SHARE[1]; and set qemu_share $QEMU_SHARE[1]

    set -l efi_code "$qemu_share/edk2-aarch64-code.fd"
    set -l efi_vars_template "$qemu_share/edk2-arm-vars.fd"

    if not test -f "$qvm_disk"
        echo "Disk image not found: $qvm_disk"
        return 1
    end

    if not test -f "$efi_code"
        echo "UEFI firmware not found: $efi_code"
        echo "Try: brew reinstall qemu"
        return 1
    end

    if not test -f "$qvm_efi_vars"
        if not test -f "$efi_vars_template"
            echo "UEFI vars template not found: $efi_vars_template"
            echo "Try: brew reinstall qemu"
            return 1
        end

        mkdir -p (dirname "$qvm_efi_vars")
        cp "$efi_vars_template" "$qvm_efi_vars"; or return 1
        chmod u+w "$qvm_efi_vars"
    end

    set -l ssh_forward "tcp:127.0.0.1:$qvm_ssh_port-:22"

    set -l args \
        -name "$qvm_title" \
        -machine virt \
        -accel hvf \
        -cpu host \
        -smp "$qvm_cpus" \
        -m "$qvm_mem" \
        -nodefaults \
        -no-user-config \
        -drive "if=pflash,format=raw,readonly=on,file=$efi_code" \
        -drive "if=pflash,format=raw,file=$qvm_efi_vars" \
        -drive "if=none,id=disk0,file=$qvm_disk,format=qcow2,cache=writeback,discard=unmap,detect-zeroes=unmap" \
        -device "virtio-blk-pci,drive=disk0,bootindex=2,addr=$qvm_disk_addr" \
        -netdev "user,id=net0,ipv6=off,hostfwd=$ssh_forward" \
        -device "virtio-net-pci,netdev=net0,addr=$qvm_net_addr" \
        -device virtio-rng-device

    if set -q _flag_install[1]
        set -l iso $_flag_install[1]

        if not test -f "$iso"
            echo "Installer ISO not found: $iso"
            return 1
        end

        set -a args \
           -drive "if=none,id=install_iso,format=raw,media=cdrom,readonly=on,file=$iso" \
           -device "virtio-blk-device,drive=install_iso,bootindex=1"
    end

    if test "$qvm_gui" = 1
        set -a args \
            -device virtio-gpu-pci \
            -display "$qvm_display" \
            -device qemu-xhci \
            -device usb-kbd \
            -device usb-tablet
    else
        set -a args -display none
    end

    set -a args \
        -monitor none \
        -serial stdio

    set -a args $qvm_extra_args

    echo "Starting VM: $qvm_title"
    echo "Disk: $qvm_disk"
    echo "CPU/RAM: $qvm_cpus vCPU, $qvm_mem"
    echo "Mode: "(test "$qvm_gui" = 1; and echo GUI; or echo headless)
    echo "SSH: ssh -p $qvm_ssh_port <user>@127.0.0.1"

    $qemu $args
end
