data "azurerm_subscription" "primary" {
}

resource "azuread_application" "github_oidc_app_reg" {
  display_name = var.application_display_name
  owners       = [data.azurerm_client_config.current.object_id]
}

resource "azuread_service_principal" "github_oidc_sp" {
  client_id = azuread_application.github_oidc_app_reg.client_id
  owners    = [data.azurerm_client_config.current.object_id]
}

resource "azurerm_role_assignment" "github_oidc_contributor_role_assignment" {
  scope                            = data.azurerm_subscription.primary.id
  role_definition_name             = "Contributor"
  principal_id                     = azuread_service_principal.github_oidc_sp.object_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}

resource "azuread_application_federated_identity_credential" "github_oidc_creds_main" {
  application_id = azuread_application.github_oidc_app_reg.id
  display_name   = "${var.github_owner_name}-${var.github_repo_name}-oidc-main"
  issuer         = var.github_issuer
  audiences      = [var.default_audience_name]
  subject        = "repo:${var.github_owner_name}@${var.github_owner_id}/${var.github_repo_name}@${var.github_repo_id}:ref:refs/heads/main"
}


