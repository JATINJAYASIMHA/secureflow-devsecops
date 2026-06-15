# Resource Group
resource "azurerm_resource_group" "secureflow" {
  name     = var.resource_group_name
  location = var.location
}

# Virtual Network
resource "azurerm_virtual_network" "secureflow_vnet" {
  name                = "secureflow-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.secureflow.location
  resource_group_name = azurerm_resource_group.secureflow.name
}

# Subnet
resource "azurerm_subnet" "secureflow_subnet" {
  name                 = "secureflow-subnet"
  resource_group_name  = azurerm_resource_group.secureflow.name
  virtual_network_name = azurerm_virtual_network.secureflow_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Public IP
resource "azurerm_public_ip" "secureflow_pip" {
  name                = "secureflow-pip"
  location            = azurerm_resource_group.secureflow.location
  resource_group_name = azurerm_resource_group.secureflow.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# Network Security Group
resource "azurerm_network_security_group" "secureflow_nsg" {
  name                = "secureflow-nsg"
  location            = azurerm_resource_group.secureflow.location
  resource_group_name = azurerm_resource_group.secureflow.name

  security_rule {
    name                       = "allow-ssh"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "allow-app"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5000"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Network Interface
resource "azurerm_network_interface" "secureflow_nic" {
  name                = "secureflow-nic"
  location            = azurerm_resource_group.secureflow.location
  resource_group_name = azurerm_resource_group.secureflow.name

  ip_configuration {
    name                          = "secureflow-ipconfig"
    subnet_id                     = azurerm_subnet.secureflow_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.secureflow_pip.id
  }
}

# Associate NSG with NIC
resource "azurerm_network_interface_security_group_association" "secureflow" {
  network_interface_id      = azurerm_network_interface.secureflow_nic.id
  network_security_group_id = azurerm_network_security_group.secureflow_nsg.id
}

# Linux Virtual Machine
resource "azurerm_linux_virtual_machine" "secureflow_vm" {
  name                = "secureflow-vm"
  resource_group_name = azurerm_resource_group.secureflow.name
  location            = azurerm_resource_group.secureflow.location
  size                = "Standard_D2s_v3"
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.secureflow_nic.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

# Output the VM public IP
output "vm_public_ip" {
  value = azurerm_public_ip.secureflow_pip.ip_address
}
