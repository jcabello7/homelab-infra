variable "deploy_example_vm" {
  description = "Set to true to provision the sample VM for pipeline validation."
  type        = bool
  default     = false
}

variable "example_vm_ssh_public_key" {
  description = "Optional SSH public key injected via cloud-init; leave empty to skip."
  type        = string
  default     = ""
}
