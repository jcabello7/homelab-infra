# Homelab-Infra Agent Guide
- **Context**: Control VM drives Terraform and Ansible to manage Proxmox, Kubernetes, and Docker targets via isolated stacks under `live/<env>/<stack>`.

## Big Picture
- Each stack wraps a root Terraform module with its own Postgres-backed state (`backend.tf` + `backend.hcl`); schemas like `terraform_dev` prevent cross-environment drift.
- Providers live only in the root stack (`providers.tf`) and inherit credentials from environment variables—modules in `modules/` declare `required_providers` but stay credential-free.
- Example modules (`modules/proxmox-vm`, `modules/docker-service`, `modules/k8s-namespace`) ship as commented templates; copy them into a stack and uncomment to provision real resources.
- `docs/PROVIDERS.md` and `docs/SECRETS.md` capture the provider alias pattern and the expectation to keep secrets out of tfstate.

## Daily Flow
- Use `make plan TF_DIR=live/00-dev/proxmox` (or another stack) to run `terraform init/plan` with the correct `backend.hcl`; review the generated `tfplan.txt` before applying.
- `make apply TF_DIR=…` consumes the cached `tfplan.bin`; rerun `make plan` if you edit after generating the plan.
- `make clean TF_DIR=…` removes artifacts so future plans aren’t stale.
- Run `pre-commit install` once, then `pre-commit run -a` before large changes to cover formatting, linting, and security scanners.

## Conventions
- Keep new stacks consistent: add `backend.tf`, `backend.hcl`, `versions.tf`, `providers.tf`, and add an identifying output like `output "stack" { value = "env/stack" }`.
- When multiple provider instances are needed (e.g., several Proxmox clusters), define aliases in the root stack and hand them to modules via `providers = { proxmox = proxmox.pve01 }` as shown in `docs/PROVIDERS.md`.
- Respect the Terraform version pin (`~> 1.13.5`) and provider versions recorded in each `versions.tf`; if bumping, refresh every stack to keep them aligned.
- Do not manage the control VM itself—this is explicitly called out in `README.md`; keep automation focused on downstream infrastructure.

## Integrations & Env Vars
- Postgres backend uses `TF_PG_PASS`; the connection string template lives in every `backend.hcl` and expects the password injected via env vars.
- Proxmox automation requires `PM_API_URL`, `PM_API_TOKEN_ID`, `PM_API_TOKEN_SECRET`, and `PM_TLS_INSECURE` set in the shell before running `make` commands.
- Docker stacks depend on `DOCKER_HOST` (e.g., Unraid’s socket proxy), while Kubernetes stacks rely on `KUBECONFIG` or the default kube config path.
- Ansible isn’t wired into the Makefile yet, but inventory/playbooks can consume the Terraform outputs stored per stack once infrastructure exists.

## Safety
- Never commit `*.tfstate`, `*.tfvars`, or plaintext secrets; prefer environment variables or SOPS-encrypted vars (see `docs/SECRETS.md`).
- Always capture a plan (`tfplan.txt`) for review before applying; include that artifact in PR descriptions when proposing changes.
- If you need new Postgres schemas, follow the SQL example in `README.md` or let `terraform init` create them while connected with sufficient privileges.
- Stop and ask before rewriting or deleting unexplained changes in the workspace; the repo may contain user-edited drafts of modules/stacks.
