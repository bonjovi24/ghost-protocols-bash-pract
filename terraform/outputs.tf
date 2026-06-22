output "container_name" {
  value = docker_container.web.name
}

output "web_url" {
  value = "http://localhost:${var.web_port}"
}
