# Ejemplo activable para validar la tubería end-to-end con una VM clonada desde template.
locals {
  example_vm = {
    name           = "dev-sample"
    vmid           = 9100
    node           = "hpz2"
    pool           = "dev"
    template       = "tpl-ubuntu-24.04"
    cores          = 2
    memory         = 2048
    disk_gb        = 20
    storage        = "pve-fast"
    bridge         = "vmbr0"
    ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDQsbkw3ewHTgtmJw1eb72MLAC8Wqh7U2S6cbKi8SSOn jose@JoseDesp"
  }
}

module "dev_sample_vm" {
  count    = var.deploy_example_vm ? 1 : 0
  source   = "../../../modules/proxmox-vm"
  name     = local.example_vm.name
  vmid     = local.example_vm.vmid
  node     = local.example_vm.node
  pool     = local.example_vm.pool
  template = local.example_vm.template
  cores    = local.example_vm.cores
  memory   = local.example_vm.memory
  disk_gb  = local.example_vm.disk_gb
  storage  = local.example_vm.storage
  bridge   = local.example_vm.bridge

  ssh_public_key = var.example_vm_ssh_public_key
}

output "stack" { value = "dev/proxmox" }

output "dev_sample_vm" {
  description = "Details for the optional sample VM; null when disabled."
  value = var.deploy_example_vm ? {
    name         = module.dev_sample_vm[0].name
    vmid         = module.dev_sample_vm[0].vmid
    default_ipv4 = module.dev_sample_vm[0].default_ipv4
  } : null
}
