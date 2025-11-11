output "vmid" {
  value = proxmox_vm_qemu.this.vmid
}

output "name" {
  value = proxmox_vm_qemu.this.name
}

output "default_ipv4" {
  description = "Primary IPv4 address reported by Proxmox once the VM boots."
  value       = try(proxmox_vm_qemu.this.default_ipv4_address, null)
}
