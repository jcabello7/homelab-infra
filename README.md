# homelab-infra

Starter kit para gestionar tu **homelab** con **Terraform + Ansible** desde una **VM de control** y estado remoto en **PostgreSQL (backend `pg`)**.
Diseñado para Proxmox, Kubernetes y Docker (Unraid mediante Docker Socket Proxy). Pensado para seguridad y simplicidad (1 operador) con camino fácil a colaboración futura (Atlantis en k8s).

## Requisitos rápidos (en la VM de control)
- Terraform (recomendado via **tfenv**) y Make.
- Ansible (ansible-core) y linters opcionales (ansible-lint).
- pre-commit, tflint, tfsec/Checkov (opcional pero recomendado).
- PostgreSQL local o accesible (sólo Management/VPN).

## Estructura
```
homelab-infra/
  .gitignore
  .pre-commit-config.yaml
  .terraform-version
  .tflint.hcl
  Makefile
  modules/
    proxmox-vm/           # módulo de ejemplo (comentado) para VMs Proxmox
    k8s-namespace/        # módulo para crear namespaces (ejemplo)
    docker-service/       # módulo para contenedor Docker (ejemplo)
  live/
    dev/
      proxmox/            # estado propio (schema terraform_dev)
      k8s-cluster/        # estado propio
      k8s-addons/         # estado propio
      containers/         # estado propio
    test/
      ...                 # igual que dev, con schema terraform_test
    prod/
      ...                 # igual que dev, con schema terraform_prod
```

Cada carpeta `live/<entorno>/<stack>` tiene su **propio tfstate** (backend `pg` con `schema_name` distinto), así un `apply` afecta sólo a ese stack.

## Backend `pg` (tfstate)
Crea DB/usuario (ejemplo rápido):
```sql
CREATE DATABASE tfstate;
CREATE USER tfuser WITH ENCRYPTED PASSWORD 'cambia_esto';
GRANT CONNECT ON DATABASE tfstate TO tfuser;
-- Los schemas se crean al primer init, o puedes precrearlos:
CREATE SCHEMA terraform_dev AUTHORIZATION tfuser;
CREATE SCHEMA terraform_test AUTHORIZATION tfuser;
CREATE SCHEMA terraform_prod AUTHORIZATION tfuser;
```

Variables de entorno típicas en la VM (usa `direnv` o export manual):
```bash
export TF_PG_PASS='cambia_esto'         # password postgres para el backend
# Proxmox (Telmate/proxmox)
export PM_API_URL='https://pve01.corp:8006/api2/json'
export PM_API_TOKEN_ID='tf-bot@pve!proxmox_dev'
export PM_API_TOKEN_SECRET='...'
export PM_TLS_INSECURE='false'
# Docker (Unraid vía Docker Socket Proxy)
export DOCKER_HOST='tcp://dockerproxy.corp:2375'
# Kubernetes
export KUBECONFIG='/etc/terraform/kubeconfigs/dev-kubeconfig'
```

## Flujo de trabajo
```bash
# 1) Instala/tools
tfenv install && tfenv use
pre-commit install
pre-commit run -a     # primera vez

# 2) Dev / Proxmox (ejemplo)
make plan  TF_DIR=live/dev/proxmox
# revisa live/dev/proxmox/tfplan.txt
make apply TF_DIR=live/dev/proxmox
```

## Secretos
- **Evita** crear `kubernetes_secret` o outputs sensibles: el tfstate puede almacenarlos.
- Preferido hoy: **variables de entorno** (prooviders las soportan). Mantén el disco cifrado.
- Alternativas: **SOPS** con `*.enc.tfvars` o gestor de secretos (1Password/Vault) inyectando envs en ejecución.

## Atlantis (futuro)
Cuando seáis 2–3 personas: instala Atlantis en k8s o VM y apunta al **mismo Postgres**; no hay que migrar estados. El repo ya está preparado para PRs/linters.

---

**IMPORTANTE**: esta VM de control **no debe** ser gestionada por Terraform. Mantén repos/separación clara y/o `prevent_destroy` si alguna vez la declaras.
