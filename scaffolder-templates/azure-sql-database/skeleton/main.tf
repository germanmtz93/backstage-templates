resource "azurerm_resource_group" "${{ values.database_name }}" {
  name     = "rg-${{ values.database_name }}-gen-001"
  location = "eastus"
}

resource "random_pet" "${{ values.database_name }}" {
  keepers = {
    # Generate a new pet name each time we switch to a new AMI id
    name = "${{ values.database_name }}"
  }
}

resource "azurerm_mssql_server" "${{ values.database_name }}" {
  name                = "${{ values.database_name }}-${random_pet.${{ values.database_name}}.id}"
  resource_group_name = azurerm_resource_group.${{ values.database_name }}.name
  location            = azurerm_resource_group.${{ values.database_name }}.location
  version             = "12.0"
  minimum_tls_version = "1.2"

  administrator_login          = "${{ values.admin_username }}"
  administrator_login_password = var.administrator_login_password

  azuread_administrator {
    azuread_authentication_only = true
    login_username              = "AzureAD Admin"
    object_id                   = "fb8a7acc-f3a0-4ef6-b7d8-adb5cf7a665e"
  }

  tags = {
    environment = "Development"
  }
}

resource "azurerm_mssql_database" "${{ values.database_name }}" {
  server_id      = azurerm_mssql_server.${{ values.database_name }}.id
  name           = "${{ values.database_name }}"
  collation      = "SQL_Latin1_General_CP1_CI_AS"
  license_type   = "LicenseIncluded"
  sku_name       = "S0"
  zone_redundant = false

  tags = {
    environment = "Development"
  }
}

resource "azurerm_mssql_firewall_rule" "${{ values.database_name }}" {
  name             = "AllowAzure"
  server_id        = azurerm_mssql_server.${{ values.database_name }}.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}
