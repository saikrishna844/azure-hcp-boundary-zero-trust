output "resource_group_name" {
  description = "Name of the Boundary lab resource group"
  value       = azurerm_resource_group.boundary_lab.name
}

output "resource_group_location" {
  description = "Azure region of the Boundary lab"
  value       = azurerm_resource_group.boundary_lab.location
}

output "resource_group_id" {
  description = "Resource Group ID"
  value       = azurerm_resource_group.boundary_lab.id
}

output "access_vnet_name" {
  description = "Boundary access VNet name"
  value       = azurerm_virtual_network.access.name
}

output "private_vnet_name" {
  description = "Boundary private VNet name"
  value       = azurerm_virtual_network.private.name
}

output "ingress_subnet_id" {
  description = "Boundary ingress worker subnet ID"
  value       = azurerm_subnet.ingress.id
}

output "egress_subnet_id" {
  description = "Boundary egress worker subnet ID"
  value       = azurerm_subnet.egress.id
}

output "target_subnet_id" {
  description = "Private target subnet ID"
  value       = azurerm_subnet.target.id
}

output "network_summary" {
  description = "Boundary lab network ranges"

  value = {
    access_vnet    = var.access_vnet_cidr
    ingress_subnet = var.ingress_subnet_cidr
    private_vnet   = var.private_vnet_cidr
    egress_subnet  = var.egress_subnet_cidr
    target_subnet  = var.target_subnet_cidr
  }
}

output "ingress_public_ip" {
  description = "Public IP address of Boundary ingress worker"
  value       = azurerm_public_ip.ingress.ip_address
}

output "ingress_private_ip" {
  description = "Private IP address of Boundary ingress worker"
  value       = azurerm_network_interface.ingress.private_ip_address
}

output "egress_private_ip" {
  description = "Private IP address of Boundary egress worker"
  value       = azurerm_network_interface.egress.private_ip_address
}

output "target_private_ip" {
  description = "Private IP address of target VM"
  value       = azurerm_network_interface.target.private_ip_address
}

output "ssh_ingress_command" {
  description = "SSH command for ingress worker"
  value       = "ssh -i ~/.ssh/boundary_lab ${var.admin_username}@${azurerm_public_ip.ingress.ip_address}"
}