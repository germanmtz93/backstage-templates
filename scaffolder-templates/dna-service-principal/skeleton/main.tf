module "federated_identities" {
  source          = "git@github.com:speedboat-demo/federated-identity.git"
  spn_name        = "${{values.spn_name}}"
  repository_name = "${{values.repository_name}}"
  environment     = "${{values.environment}}"

}