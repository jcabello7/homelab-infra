# Aquí declaras add-ons de plataforma (ExternalDNS, cert-manager, ExternalSecrets...)
# Ejemplo (comentado):
# resource "kubernetes_namespace" "addons" { metadata { name = "addons" } }
output "stack" { value = "dev/k8s-addons" }
