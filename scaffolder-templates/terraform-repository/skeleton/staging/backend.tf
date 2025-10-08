terraform {
  backend "azurerm" {
    resource_group_name  = "backstage-demo"
    storage_account_name = "boxboatbackstagedemo"
    container_name       = "backstage"      
    key                  = "staging/${{values.destination.repo}}/terraform.tfstate"
    use_oidc             = true
  }
}