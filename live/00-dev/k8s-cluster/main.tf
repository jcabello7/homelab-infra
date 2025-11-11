# Aquí declaras cluster y add-ons base (CNI/CSI/Ingress/etc.) vía Helm/Kubernetes.
# Ejemplo de namespace con módulo (comentado):
# module "ns_demo" {
#   source = "../../../modules/k8s-namespace"
#   name   = "demo"
# }
output "stack" { value = "dev/k8s-cluster" }
