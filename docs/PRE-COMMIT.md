# pre-commit en homelab-infra

## Instalación inicial
1. Asegúrate de tener `pipx` o `pip` disponible (`pipx install pre-commit` recomendado).
2. Dentro del repositorio ejecuta:
   ```bash
   pre-commit install
   ```
   Esto instala el hook de git que validará cada commit.

## Ejecución manual
- Primer arranque o después de actualizar hooks:
  ```bash
  pre-commit run -a
  ```
- Para un archivo concreto:
  ```bash
  pre-commit run terraform_fmt -- files.tf
  ```

## Hooks definidos (ver `.pre-commit-config.yaml`)
- `terraform_fmt`: formatea `.tf` automáticamente.
- `tflint` y `terraform_validate`: detectan problemas de estilo y sintaxis.
- `tfsec`/`checkov` (si se habilitan) aportan análisis de seguridad.

## Actualizar versiones
```bash
pre-commit autoupdate
```
Revisa el diff y haz commit para mantener alineadas las herramientas.

## Consejos
- Ejecuta `pre-commit run -a` antes de abrir un PR o aplicar cambios, así caches los problemas locales.
- Si un hook necesita variables (por ejemplo `TF_PG_PASS`), exporta el entorno antes de lanzar el comando.
