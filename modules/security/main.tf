data "azuread_client_config" "current" {}

resource "azuread_group" "readers" {
  display_name     = "sg-northstar-readers"
  owners           = [data.azuread_client_config.current.object_id]
  security_enabled = true

  members = [
    # azuread_user.example.object_id,
    /* more users */
  ]
}

resource "azuread_group" "operators" {
  display_name     = "sg-northstar-operators"
  owners           = [data.azuread_client_config.current.object_id]
  security_enabled = true

  members = [
    # azuread_user.example.object_id,
    /* more users */
  ]
}

resource "azurerm_role_assignment" "readers_assignment" {
  scope                = var.resource_group_id
  role_definition_name = "Reader"
  principal_id         = azuread_group.readers.object_id
}

resource "azurerm_role_assignment" "vm_contributor_assignment" {
  scope                = var.resource_group_id
  role_definition_name = "Virtual Machine Contributor"
  principal_id         = azuread_group.operators.object_id
}