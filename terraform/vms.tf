# =====================================================
# INGRESS WORKER PUBLIC IP
# =====================================================

resource "azurerm_public_ip" "ingress" {
  name                = "pip-boundary-ingress"
  resource_group_name = azurerm_resource_group.boundary_lab.name
  location            = azurerm_resource_group.boundary_lab.location

  allocation_method = "Static"
  sku               = "Standard"

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Boundary Ingress Worker"
  }
}

# =====================================================
# INGRESS WORKER NETWORK INTERFACE
# =====================================================

resource "azurerm_network_interface" "ingress" {
  name                = "nic-boundary-ingress"
  resource_group_name = azurerm_resource_group.boundary_lab.name
  location            = azurerm_resource_group.boundary_lab.location

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.ingress.id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.ingress_private_ip
    public_ip_address_id          = azurerm_public_ip.ingress.id
  }

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# =====================================================
# EGRESS WORKER NETWORK INTERFACE
# =====================================================

resource "azurerm_network_interface" "egress" {
  name                = "nic-boundary-egress"
  resource_group_name = azurerm_resource_group.boundary_lab.name
  location            = azurerm_resource_group.boundary_lab.location

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.egress.id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.egress_private_ip
  }

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# =====================================================
# TARGET VM NETWORK INTERFACE
# =====================================================

resource "azurerm_network_interface" "target" {
  name                = "nic-private-target"
  resource_group_name = azurerm_resource_group.boundary_lab.name
  location            = azurerm_resource_group.boundary_lab.location

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.target.id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.target_private_ip
  }

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# =====================================================
# INGRESS WORKER VM
# =====================================================

resource "azurerm_linux_virtual_machine" "ingress" {
  name                = "vm-boundary-ingress"
  resource_group_name = azurerm_resource_group.boundary_lab.name
  location            = azurerm_resource_group.boundary_lab.location
  size                = var.vm_size

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.ingress.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Role        = "Boundary Ingress Worker"
  }
}

# =====================================================
# EGRESS WORKER VM
# =====================================================

resource "azurerm_linux_virtual_machine" "egress" {
  name                = "vm-boundary-egress"
  resource_group_name = azurerm_resource_group.boundary_lab.name
  location            = azurerm_resource_group.boundary_lab.location
  size                = var.vm_size

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.egress.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Role        = "Boundary Egress Worker"
  }
}

# =====================================================
# PRIVATE TARGET VM
# =====================================================

resource "azurerm_linux_virtual_machine" "target" {
  name                = "vm-private-target"
  resource_group_name = azurerm_resource_group.boundary_lab.name
  location            = azurerm_resource_group.boundary_lab.location
  size                = var.vm_size

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.target.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = {
    Project     = "HCP Boundary Zero Trust"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Role        = "Private SSH Target"
  }
}