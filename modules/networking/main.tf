// Virtual Network
resource "azurerm_virtual_network" "network" {
  name                = "server-network"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = {
    environment = var.environment
    Client      = var.client
    Project     = var.project
  }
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
  address_prefixes     = ["10.0.3.0/26"]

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

  tags = {
    environment = var.environment
    Client      = var.client
    Project     = var.project
  }
}


///////////////////////////////////////
// Bastion Public IP
resource "azurerm_public_ip" "bastionip" {
  name                = "bastionpip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    environment = var.environment
    Client      = var.client
    Project     = var.project
  }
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

  tags = {
    environment = var.environment
    Client      = var.client
    Project     = var.project
  }
}


resource "azurerm_network_security_group" "network" {
  name                = "NSSecurityGroup1"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = {
    environment = var.environment
    Client      = var.client
    Project     = var.project
  }
}

resource "azurerm_network_security_rule" "Allow-Bastion-RDP" {
  name                        = "Allow-Bastion-RDP"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefix       = azurerm_subnet.bastion.address_prefixes[0]
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.network.name
}

resource "azurerm_subnet_network_security_group_association" "server_association" {
  subnet_id                 = azurerm_subnet.server.id
  network_security_group_id = azurerm_network_security_group.network.id
}
