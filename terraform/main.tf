terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }

    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "docker" {}

resource "docker_network" "challenge_network" {
  name = "devops_challenge_network"
}

resource "docker_image" "ubuntu" {
  name = "ubuntu:22.04"
}

# TODO: Fix Port mapping issue on docker container

resource "docker_container" "web" {
  name  = "devops_challenge_web"
  image = docker_image.ubuntu.image_id

  command = [
    "bash",
    "-c",
    "apt-get update && apt-get install -y python3 && tail -f /dev/null"
  ]

  networks_advanced {
    name = docker_network.challenge_network.name
  }

  ports {
    internal = 3000
    external = var.web_port
  }
}

# TODO: Prepare inventory.ini file for ansible to set the docker container name
resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0644"
  
  content = templatefile("${path.module}/inventory.tpl", {
    container_name  = docker_container.web.name
    
  })
}
