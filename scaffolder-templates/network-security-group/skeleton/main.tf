resource "azurerm_network_security_group" "${{ values.terraform_name }}" {
  name                = "${{ values.resource_name }}"
  location            = "${{ values.location }}" 
  resource_group_name = "${{ values.resource_group }}"

  tags = {
    environment = "Staging"
  }
}