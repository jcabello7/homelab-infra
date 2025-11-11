#!/usr/bin/env python3
"""Render a tiny Ansible inventory from the Terraform sample VM output."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--input",
        default="examples/ansible/dev_vm.json",
        type=Path,
        help="JSON con la salida de terraform output -json dev_sample_vm",
    )
    parser.add_argument(
        "--output",
        default="examples/ansible/inventory.ini",
        type=Path,
        help="Archivo INI que se actualizará con el host de la VM.",
    )
    parser.add_argument(
        "--user",
        default="ubuntu",
        help="Usuario SSH para el playbook (coincide con cloud-init).",
    )
    parser.add_argument(
        "--address",
        default=None,
        help="IP/host a usar si el estado aún no refleja default_ipv4.",
    )
    parser.add_argument(
        "--name",
        default=None,
        help="Nombre del host a usar si deseas sobrescribir el del estado.",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    if not args.input.exists():
        sys.stderr.write(f"No se encontró {args.input}. Ejecuta terraform output primero.\n")
        return 1

    data = json.loads(args.input.read_text())
    if not data:
        sys.stderr.write("El JSON está vacío; ¿se ha aprovisionado la VM de ejemplo?\n")
        return 1

    name = args.name or data.get("name")
    address = args.address or data.get("default_ipv4")

    if not name:
        sys.stderr.write("No se encontró 'name' ni se proporcionó --name.\n")
        return 1

    if not address:
        sys.stderr.write(
            "No hay dirección disponible. Espera a que Proxmox reporte default_ipv4 o pasa --address.\n"
        )
        return 1

    inventory_lines = [
        "[dev_sample]",
        f"{name} ansible_host={address} ansible_user={args.user}",
        "",
    ]
    args.output.write_text("\n".join(inventory_lines))
    print(f"Inventario actualizado en {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
