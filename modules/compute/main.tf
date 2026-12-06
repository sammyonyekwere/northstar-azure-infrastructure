resource "azurerm_windows_virtual_machine" "iis_vm" {
  name                = "ns-iis-vm"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = "Standard_B4ms"
  admin_username      = var.vm_username
  admin_password      = var.vm_password
  network_interface_ids = [
    var.network_interface_id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2016-Datacenter"
    version   = "latest"
  }

  tags = {
    environment = var.environment
    Client      = var.client
    Project     = var.project
  }
}



resource "azurerm_virtual_machine_extension" "iis_vm_extension" {
  name                 = "ns-iis-extension"
  virtual_machine_id   = azurerm_windows_virtual_machine.iis_vm.id
  publisher            = "Microsoft.Compute"
  type                 = "CustomScriptExtension"
  type_handler_version = "1.10"

  settings = jsonencode({
    commandToExecute = "powershell.exe -NoProfile -ExecutionPolicy Bypass -Command \"Install-WindowsFeature -Name Web-Server -IncludeManagementTools\""
  })


  tags = {
    environment = var.environment
    Client      = var.client
    Project     = var.project
  }
}

resource "azurerm_virtual_machine_extension" "ama" {
  name                 = "AzureMonitorWindowsAgent"
  virtual_machine_id   = azurerm_windows_virtual_machine.iis_vm.id
  publisher            = "Microsoft.Azure.Monitor"
  type                 = "AzureMonitorWindowsAgent"
  type_handler_version = "1.0"
}