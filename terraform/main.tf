resource "azurerm_resource_group" "boundary_lab" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}