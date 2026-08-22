# =====================================================
# INGRESS WORKER NSG
# =====================================================

resource "azurerm_network_security_group" "ingress" {
  name                = "nsg-boundary-ingress"
  location            = azurerm_resource_group.boundary_lab.location
  resource_group_name = azurerm_resource_group.boundary_lab.name

  # Allow the downstream egress worker to connect
  # to the ingress worker Boundary proxy listener.
  security_rule {
    name                       = "Allow-SSH-From-Admin"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.admin_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-Egress-Worker-9202"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "9202"
    source_address_prefix      = var.egress_subnet_cidr
    destination_address_prefix = "*"
  }


  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# =====================================================
# EGRESS WORKER NSG
# =====================================================

resource "azurerm_network_security_group" "egress" {
  name                = "nsg-boundary-egress"
  location            = azurerm_resource_group.boundary_lab.location
  resource_group_name = azurerm_resource_group.boundary_lab.name

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# =====================================================
# TARGET VM NSG
# =====================================================

resource "azurerm_network_security_group" "target" {
  name                = "nsg-private-target"
  location            = azurerm_resource_group.boundary_lab.location
  resource_group_name = azurerm_resource_group.boundary_lab.name

  # Only the Boundary egress subnet can SSH to targets.
  security_rule {
    name                       = "Allow-SSH-From-Boundary-Egress"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.egress_subnet_cidr
    destination_address_prefix = "*"
  }

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# =====================================================
# NSG ASSOCIATIONS
# =====================================================

resource "azurerm_subnet_network_security_group_association" "ingress" {
  subnet_id                 = azurerm_subnet.ingress.id
  network_security_group_id = azurerm_network_security_group.ingress.id
}

resource "azurerm_subnet_network_security_group_association" "egress" {
  subnet_id                 = azurerm_subnet.egress.id
  network_security_group_id = azurerm_network_security_group.egress.id
}

resource "azurerm_subnet_network_security_group_association" "target" {
  subnet_id                 = azurerm_subnet.target.id
  network_security_group_id = azurerm_network_security_group.target.id
}