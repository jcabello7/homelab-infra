# módulo `proxmox-vm` (ejemplo)

Esqueleto para crear VMs en Proxmox mediante el provider `Telmate/proxmox`.
Incluye un recurso `proxmox_vm_qemu` listo para clonar plantillas cloud-init.

## Inputs sugeridos
- name, vmid, node, pool
- template (plantilla cloud-init), cores, memory, disk, net bridge

## Uso (ejemplo)
```hcl
module "vm_app01" {
  source  = "../../modules/proxmox-vm"
  name    = "app01"
  vmid    = 1101
  node    = "pve01"
  pool    = "dev"
  cores   = 2
  memory  = 4096
  disk_gb = 40
  bridge  = "vmbr0"
  template = "ubuntu-24.04-cloudinit"
}
```
