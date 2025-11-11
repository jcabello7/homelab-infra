# Dónde configurar los *providers* en Terraform

## Regla general
- **Configura las credenciales y endpoints de los providers en el *root module*** (las carpetas `live/...`).
- **Los módulos reutilizables** (`modules/...`) **solo declaran** `required_providers` y **usan** recursos `proxmox_*`, `kubernetes_*`, `docker_*`.
- Si necesitas **múltiples instancias** del mismo provider (aliases), créalas en el root y **pásalas al módulo** vía `providers = {}`.

## Ejemplos

### 1) Root: un solo Proxmox
```hcl
# live/dev/proxmox/providers.tf
provider "proxmox" {
  # Toma PM_API_URL, PM_API_TOKEN_ID, PM_API_TOKEN_SECRET, PM_TLS_INSECURE del entorno
}
module "vm_app01" {
  source = "../../../modules/proxmox-vm"
  # (no hay provider aquí, hereda el del root)
}
```

### 2) Root: múltiples Proxmox (aliases)
```hcl
provider "proxmox" {
  alias              = "pve01"
  # env/vars para el cluster pve01
}
provider "proxmox" {
  alias              = "pve02"
  # env/vars para el cluster pve02
}

module "vm_pve01" {
  source    = "../../../modules/proxmox-vm"
  providers = { proxmox = proxmox.pve01 }
}

module "vm_pve02" {
  source    = "../../../modules/proxmox-vm"
  providers = { proxmox = proxmox.pve02 }
}
```

### 3) Root: Docker en Unraid y Kubernetes en k8s
```hcl
provider "docker" {
  # DOCKER_HOST=tcp://dockerproxy.corp:2375
}
provider "kubernetes" {
  # Usa KUBECONFIG o un bloque explícito si lo prefieres
}

module "nginx" {
  source = "../../../modules/docker-service"
}

module "ns_demo" {
  source = "../../../modules/k8s-namespace"
  name   = "demo"
}
```

## ¿Por qué no configurar el provider dentro del módulo?
- **Reutilización**: el mismo módulo funciona en distintos stacks/entornos sin hardcodear credenciales.
- **Seguridad**: centralizas secretos/endpoints en el root (ENV, SOPS, gestor de secretos).
- **Múltiples instancias**: solo el root puede definir **aliases** y pasarlos a módulos.
- **Versionado limpio**: los módulos solo fijan `required_providers`; el root decide credenciales y dónde apuntan.
