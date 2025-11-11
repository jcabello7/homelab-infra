resource "proxmox_vm_qemu" "this" {
  name        = var.name
  vmid        = var.vmid
  target_node = var.node
  pool        = var.pool
  clone       = var.template
  full_clone  = true

  cpu { cores = var.cores }
  memory = var.memory
  scsihw = "virtio-scsi-pci"

  disk {
    slot     = "scsi0"
    size     = "${var.disk_gb}G"
    storage  = var.storage
    iothread = true
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = var.bridge
  }

  ipconfig0 = "dhcp"
  ssh_user  = "ubuntu"
  sshkeys   = trimspace(var.ssh_public_key)

  lifecycle {
    ignore_changes = [
      # Permite que cloud-init gestione red/usuario sin que Terraform reprovisione.
      ipconfig0,
      sshkeys,
    ]
  }
}
