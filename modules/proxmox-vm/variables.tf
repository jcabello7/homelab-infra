variable "name" {
  type = string
}

variable "vmid" {
  type = number
}

variable "node" {
  type = string
}

variable "pool" {
  type = string
}

variable "template" {
  type = string
}

variable "cores" {
  type    = number
  default = 2
}

variable "memory" {
  type    = number
  default = 2048
}

variable "disk_gb" {
  type    = number
  default = 20
}

variable "storage" {
  type    = string
  default = "local-lvm"
}

variable "bridge" {
  type    = string
  default = "vmbr0"
}

variable "ssh_public_key" {
  type    = string
  default = ""
}
