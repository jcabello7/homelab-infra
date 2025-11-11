resource "proxmox_pool" "smoke" {
  poolid  = "tf-smoke-dev"
  comment = "smoke test - safe to delete"
}

output "pool" { value = proxmox_pool.smoke.poolid }
