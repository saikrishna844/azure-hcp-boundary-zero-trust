# =====================================================
# ACCESS VNET
# =====================================================

resource "azurerm_virtual_network" "access" {
  name                = "vnet-boundary-access-lab"
  address_space       = [var.access_vnet_cidr]
  location            = azurerm_resource_group.boundary_lab.location
  resource_group_name = azurerm_resource_group.boundary_lab.name

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Boundary Access Network"
  }
}

# =====================================================
# INGRESS WORKER SUBNET
# =====================================================

resource "azurerm_subnet" "ingress" {
  name                 = "snet-boundary-ingress"
  resource_group_name  = azurerm_resource_group.boundary_lab.name
  virtual_network_name = azurerm_virtual_network.access.name
  address_prefixes     = [var.ingress_subnet_cidr]
}

# =====================================================
# PRIVATE VNET
# =====================================================

resource "azurerm_virtual_network" "private" {
  name                = "vnet-boundary-private-lab"
  address_space       = [var.private_vnet_cidr]
  location            = azurerm_resource_group.boundary_lab.location
  resource_group_name = azurerm_resource_group.boundary_lab.name

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Boundary Private Network"
  }
}

# =====================================================
# EGRESS WORKER SUBNET
# =====================================================

resource "azurerm_subnet" "egress" {
  name                 = "snet-boundary-egress"
  resource_group_name  = azurerm_resource_group.boundary_lab.name
  virtual_network_name = azurerm_virtual_network.private.name
  address_prefixes     = [var.egress_subnet_cidr]
}

# =====================================================
# PRIVATE TARGET SUBNET
# =====================================================

resource "azurerm_subnet" "target" {
  name                 = "snet-private-target"
  resource_group_name  = azurerm_resource_group.boundary_lab.name
  virtual_network_name = azurerm_virtual_network.private.name
  address_prefixes     = [var.target_subnet_cidr]
}

# =====================================================
# VNET PEERING
# Access VNet -> Private VNet
# =====================================================

resource "azurerm_virtual_network_peering" "access_to_private" {
  name                      = "peer-access-to-private"
  resource_group_name       = azurerm_resource_group.boundary_lab.name
  virtual_network_name      = azurerm_virtual_network.access.name
  remote_virtual_network_id = azurerm_virtual_network.private.id

  allow_virtual_network_access = true
}

# =====================================================
# VNET PEERING
# Private VNet -> Access VNet
# =====================================================

resource "azurerm_virtual_network_peering" "private_to_access" {
  name                      = "peer-private-to-access"
  resource_group_name       = azurerm_resource_group.boundary_lab.name
  virtual_network_name      = azurerm_virtual_network.private.name
  remote_virtual_network_id = azurerm_virtual_network.access.id

  allow_virtual_network_access = true
}

