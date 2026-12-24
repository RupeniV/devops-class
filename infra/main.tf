terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
  backend "local" {
    path = "/var/lib/jenkins/lab-state/terraform.tfstate"
  }
}
provider "docker" {}
resource "docker_network" "lab" {
  name = "classnet"
}
