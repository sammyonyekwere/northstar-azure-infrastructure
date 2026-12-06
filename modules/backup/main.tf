resource "azurerm_recovery_services_vault" "rsv_northstar" {
  name                = "rsv-northstar"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
}


resource "azurerm_backup_policy_vm" "backup_policy" {
  name                = "ns-recovery-vault-policy"
  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.rsv_northstar.name

  timezone = "UTC"

  backup {
    frequency = "Daily"
    time      = "23:00"
  }

  retention_daily {
    count = 30
  }


}

resource "azurerm_backup_protected_vm" "vm1" {
  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.rsv_northstar.name
  source_vm_id        = var.virtual_machine_id
  backup_policy_id    = azurerm_backup_policy_vm.backup_policy.id
}