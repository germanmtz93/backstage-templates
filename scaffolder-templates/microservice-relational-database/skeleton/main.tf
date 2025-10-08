resource "azurerm_network_security_group" "${{ values.terraform_name }}" {
  name                = "${{ values.service_name }}"
  location            = "${{ values.location }}" 
  resource_group_name = "${{ values.resource_name }}"

  tags = {
    environment = "Production"
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "app_resource_group" {
  name     = "${{ values.resource_name }}"
  location = "${{ values.location}}"
}

resource "azurerm_key_vault" "app_keyvault" {
  name                        = "${{ values.service_name }}"
  location                    = azurerm_resource_group.app_keyvault.location
  resource_group_name         = azurerm_resource_group.app_keyvault.name
  enabled_for_disk_encryption = true
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false

  sku_name = "standard"

  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    key_permissions = [
      "Get",
    ]

    secret_permissions = [
      "Get",
    ]

    storage_permissions = [
      "Get",
    ]
  }
}

resource "azurerm_postgresql_server" "psql_server" {
  name                = "psql_server-${{ values.service_name }}"
  location            = azurerm_resource_group.app_resource_group.location
  resource_group_name = azurerm_resource_group.app_resource_group.name

  sku_name = "B_Gen5_2"

  storage_mb                   = 5120
  backup_retention_days        = 7
  geo_redundant_backup_enabled = false
  auto_grow_enabled            = true

  administrator_login          = "psqladmin"
  administrator_login_password = "H@Sh1CoR3!"
  version                      = "9.5"
  ssl_enforcement_enabled      = true
}

resource "azurerm_postgresql_database" "psql_db" {
  name                = "main"
  resource_group_name = azurerm_resource_group.app_resource_group.name
  server_name         = azurerm_postgresql_server.psql_server.name
  charset             = "UTF8"
  collation           = "English_United States.1252"
}

resource "azurerm_kubernetes_cluster" "aks_cluster" {
  name                = "aks-${{ values.service_name }}"
  location            = azurerm_resource_group.app_resource_group.location
  resource_group_name = azurerm_resource_group.app_resource_group.name
  dns_prefix          = "${{ values.service_name }}"

  default_node_pool {
    name       = "default"
    node_count = 1
    vm_size    = "Standard_D2_v2"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = "Production"
  }
}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.aks_cluster.kube_config.0.client_certificate
  sensitive = true
}

output "kube_config" {
  value = azurerm_kubernetes_cluster.aks_cluster.kube_config_raw

  sensitive = true
}