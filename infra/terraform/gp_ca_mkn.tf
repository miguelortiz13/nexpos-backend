# Solicitud 1 de CloudOps Copilot: Servicio (Container App), nivel S. Desde aquí es código del proyecto.

module "ca_mkn_naming" {
  source = "git::https://github.com/miguelortiz13/terraform-modules-iac.git//modules/azure/naming?ref=v0.4.0"

  project     = "nexpos"
  environment = "prod"
  location    = "eastus2"
  instance    = "mkn"
  unique_seed = "${data.azurerm_client_config.current.subscription_id}-mkn"
  owner       = var.owner
  repository  = "miguelortiz13/nexpos-backend"
}

# La identidad del servicio: dale acceso a lo que use (base, bóveda).
module "ca_mkn_identity" {
  source = "git::https://github.com/miguelortiz13/terraform-modules-iac.git//modules/azure/user-assigned-identity?ref=v0.4.0"

  name                = "${module.ca_mkn_naming.names.user_assigned_identity}-ca"
  resource_group_name = module.rg.name
  location            = "eastus2"
  tags                = module.ca_mkn_naming.tags
}

# La imagen es de ejemplo: el pipeline del proyecto publica la suya.
module "ca_mkn" {
  source = "git::https://github.com/miguelortiz13/terraform-modules-iac.git//modules/azure/container-app?ref=v0.4.0"

  name                         = module.ca_mkn_naming.names.container_app
  resource_group_name          = module.rg.name
  container_app_environment_id = module.cae.id
  identity_ids                 = [module.ca_mkn_identity.id]
  tags                         = module.ca_mkn_naming.tags

  cpu          = 0.25
  memory       = "0.5Gi"
  min_replicas = 0
  max_replicas = 1

  ingress = {
    target_port = 80
  }
}

output "ca_mkn_url" {
  description = "URL del servicio mkn."
  value       = module.ca_mkn.url
}
