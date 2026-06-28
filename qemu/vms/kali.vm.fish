# Copy to ~/qemu/vms/kali/vm.fish
set qvm_title kali
set qvm_disk "$vm_dir/disk.qcow2"
set qvm_efi_vars "$vm_dir/efi-vars.fd"

set qvm_mem 8G
set qvm_cpus 6
set qvm_ssh_port 2223

# Desktop installer needs GUI.
set qvm_gui 1
set qvm_display "cocoa,show-cursor=on"
