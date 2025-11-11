# Gestión de secretos (resumen)

## Recomendado hoy (1 operador)
- **Variables de entorno** para providers (PM_*, DOCKER_HOST, KUBECONFIG).
- Disco cifrado y acceso SSH sólo por VPN.

## Alternativas
- **SOPS + *.enc.tfvars**: versiona cifrado y descifra a /tmp para plan/apply.
- **Gestor de secretos** (1Password/Vault/Doppler): inyecta envs en ejecución (p.ej., `op run -- terraform plan ...`).

## Evita
- `kubernetes_secret` con datos sensibles gestionado por Terraform (acaban en el tfstate).
- Subir `*.tfstate`, `*.tfvars` o `.env` al repositorio.
