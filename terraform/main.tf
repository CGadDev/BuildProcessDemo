terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.6.0"
    }
  }
}

# Connect Terraform to Docker Desktop on Windows.
provider "docker" {
  host = "npipe:////./pipe/docker_engine"
}

# Allow Jenkins to specify which Docker image to deploy.
variable "image_name" {
  description = "Docker image created by the Jenkins pipeline."
  type        = string
}

# Reference the existing Docker image.
data "docker_image" "build_demo" {
  name = var.image_name
}

# Create a dedicated Docker network.
resource "docker_network" "demo_network" {
  name   = "build-demo-iac-network"
  driver = "bridge"
}

# Deploy the BuildProcessDemo application.
resource "docker_container" "demo" {
  name   = "build-demo-iac"
  image  = data.docker_image.build_demo.id
  memory = 768

  # Map localhost:8095 to the application's port 8081.
  ports {
    internal = 8081
    external = 8095
    ip       = "127.0.0.1"
  }

  # Connect the application to its dedicated network.
  networks_advanced {
    name = docker_network.demo_network.name
  }
}

# Display the application URL after deployment.
output "application_url" {
  description = "URL of the deployed BuildProcessDemo application."
  value       = "http://localhost:8095"
}

# Display which Docker image was deployed.
output "deployed_image" {
  description = "Docker image selected for deployment."
  value       = var.image_name
}
