data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}


module "network" {
  source              = "./modules/networking"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location
  environment         = var.environment
  client              = var.client
  project             = var.project
}

module "compute" {
  source               = "./modules/compute"
  resource_group_name  = data.azurerm_resource_group.main.name
  location             = data.azurerm_resource_group.main.location
  network_interface_id = module.network.network_interface_id
  vm_password          = var.vm_password
  vm_username          = var.vm_username
  environment          = var.environment
  client               = var.client
  project              = var.project
}

module "security" {
  source            = "./modules/security"
  resource_group_id = data.azurerm_resource_group.main.id
}

module "monitor" {
  source              = "./modules/monitoring"
  vm_id               = module.compute.virtual_machine_id
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location
}

module "backup" {
  source              = "./modules/backup"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location
  virtual_machine_id  = module.compute.virtual_machine_id
}