# Declara servicios Docker (Unraid via Docker Socket Proxy)
# Ejemplo (comentado):
# module "web" {
#   source    = "../../../modules/docker-service"
#   name      = "nginx-demo"
#   host_port = 8080
# }
output "stack" { value = "dev/containers" }
