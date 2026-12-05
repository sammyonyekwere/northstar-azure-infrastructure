terraform {
  required_version = "1.17.3"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=5.0.0"
    }
  } 

  cloud {
    
    organization = "EcoSynd"

    workspaces {
      name = "northstar-infra"
    }
  }
}