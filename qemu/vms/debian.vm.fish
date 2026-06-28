# Copy to ~/qemu/vms/debian/vm.fish
set qvm_title debian
set qvm_disk "$vm_dir/disk.qcow2"
set qvm_efi_vars "$vm_dir/efi-vars.fd"

set qvm_mem 8G
set qvm_cpus 8
set qvm_ssh_port 2222
set qvm_gui 0
