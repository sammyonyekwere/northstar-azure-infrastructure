# data "azuread_application" "northstar" {
#   client_id = var.client_id
# }

# data "azuread_service_principal" "northstar" {
#   client_id = data.azuread_application.northstar.client_id
# }

# resource "azurerm_role_assignment" "contributor" {
#   scope                = var.resource_group_id
#   role_definition_name = "Contributor"
#   principal_id         = data.azuread_service_principal.northstar.object_id
# }