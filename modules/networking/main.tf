// Virtual Network
resource "azurerm_virtual_network" "network" {
  name                = "server-network"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = var.resource_group_name
}

//// Subnets
// Server Subnet
resource "azurerm_subnet" "server" {
  name                 = "server-subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.network.name
  address_prefixes     = ["10.0.2.0/24"]
}

// Bastion subnet
resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.network.name
  address_prefixes     = ["10.0.3.0/27"]
}


// Network Interface
resource "azurerm_network_interface" "network" {
  name                = "server-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.server.id
    private_ip_address_allocation = "Dynamic"
  }
}



// Bastion Public IP
resource "azurerm_public_ip" "bastionip" {
  name                = "bastionpip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

// Bastion Host
resource "azurerm_bastion_host" "bastion" {
  name                = "bastion"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.bastion.id
    public_ip_address_id = azurerm_public_ip.bastionip.id
  }
}


resource "azurerm_network_security_group" "network" {
  name                = "NSSecurityGroup1"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = {
    environment = "Production"
  }
}

resource "azurerm_network_security_rule" "Allow-Bastion-RDP" {
  name                        = "Allow-Bastion-RDP"
  priority                    = 100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefix       = azurerm_subnet.bastion.address_prefixes[0]
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.network.name
}

# resource "azurerm_network_security_rule" "Allow-HTTP-Inbound" {
#   name                        = "Allow-HTTP-Inbound"
#   priority                    = 110
#   direction                   = "Inbound"
#   access                      = "Allow"
#   protocol                    = "Tcp"
#   source_port_range           = "*"
#   destination_port_range      = "80"
#   source_address_prefix       = "*"
#   destination_address_prefix  = "*"
#   resource_group_name         = var.resource_group_name
#   network_security_group_name = azurerm_network_security_group.network.name
# }

# resource "azurerm_network_security_rule" "Allow-HTTPS-Inbound" {
#   name                        = "Allow-HTTP-Inbound"
#   priority                    = 120
#   direction                   = "Inbound"
#   access                      = "Allow"
#   protocol                    = "Tcp"
#   source_port_range           = "*"
#   destination_port_range      = "443"
#   source_address_prefix       = "*"
#   destination_address_prefix  = "*"
#   resource_group_name         = var.resource_group_name
#   network_security_group_name = azurerm_network_security_group.network.name
# }