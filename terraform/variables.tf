variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
  sensitive   = true
}

variable "location" {
  description = "Azure region for the lab"
  type        = string
  default     = "Central India"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "boundary-zero-trust"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "lab"
}

variable "access_vnet_cidr" {
  description = "CIDR range for Boundary access VNet"
  type        = string
  default     = "10.10.0.0/16"
}

variable "ingress_subnet_cidr" {
  description = "CIDR range for Boundary ingress worker subnet"
  type        = string
  default     = "10.10.1.0/24"
}

variable "private_vnet_cidr" {
  description = "CIDR range for Boundary private VNet"
  type        = string
  default     = "10.20.0.0/16"
}

variable "egress_subnet_cidr" {
  description = "CIDR range for Boundary egress worker subnet"
  type        = string
  default     = "10.20.1.0/24"
}

variable "target_subnet_cidr" {
  description = "CIDR range for private target VM subnet"
  type        = string
  default     = "10.20.2.0/24"
}

variable "admin_username" {
  description = "Administrator username for Linux VMs"
  type        = string
  default     = "azureadmin"
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/boundary_lab.pub"
}

variable "admin_cidr" {
  description = "Public IP CIDR permitted to manage the ingress worker"
  type        = string
}

variable "vm_size" {
  description = "VM size used by the Boundary lab"
  type        = string
  default     = "Standard_B1s"
}

variable "ingress_private_ip" {
  description = "Private IP address of ingress worker"
  type        = string
  default     = "10.10.1.10"
}

variable "egress_private_ip" {
  description = "Private IP address of egress worker"
  type        = string
  default     = "10.20.1.10"
}

variable "target_private_ip" {
  description = "Private IP address of target VM"
  type        = string
  default     = "10.20.2.10"
}


