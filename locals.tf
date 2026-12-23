locals {
  project  = "threetier"
  env      = "prod"
  location = "East US"

  tags = {
    project     = "azure-three-tier-web-app"
    environment = "prod"
    managed_by  = "terraform"
  }
}