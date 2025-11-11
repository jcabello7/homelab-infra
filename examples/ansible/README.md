# Ansible quickstart

Este ejemplo muestra cómo consumir salidas de Terraform para generar inventarios puntuales desde la VM de control.

## Flujo sugerido
1. Activa y aplica la VM de ejemplo:
   ```bash
   terraform -chdir=live/00-dev/proxmox apply -var deploy_example_vm=true
   ```
2. Exporta las salidas relevantes a JSON:
   ```bash
    terraform -chdir=live/00-dev/proxmox output -json dev_sample_vm | jq '.' > examples/ansible/dev_vm.json
   ```
3. Usa `scripts/build-inventory.py` para transformar la salida en inventario dinámico para Ansible (si la VM aún no tiene IP en el estado, añade `--address <ip>`).
4. Ejecuta el playbook base:
   ```bash
   ansible-playbook -i examples/ansible/inventory.ini examples/ansible/ping.yml
   ```

## Estructura del ejemplo
- `inventory.ini`: inventario mínimo que importa hosts renderizados por el script.
- `ping.yml`: playbook de smoke test (ping + gather_facts).
- `scripts/build-inventory.py`: transforma la salida JSON de Terraform y actualiza `inventory.ini`.

> **Nota**: Mantén Ansible en este mismo repositorio mientras el enfoque sea "infra-as-code" gestionado desde la VM de control. Si el equipo o el alcance crece, evalúa separar playbooks en un repositorio dedicado y consumir las salidas publicadas (por ejemplo, vía objeto remoto o artifacts en CI).
