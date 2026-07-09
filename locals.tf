locals {
  # Secrets whose value comes from Key Vault (the sync source).
  kv_secrets = { for k, v in var.secrets : k => v if v.key_vault_id != null }

  # The resolved value for every secret: the literal, or the synced Key Vault value.
  secret_values = {
    for k, v in var.secrets : k => (
      v.key_vault_id != null ? data.azurerm_key_vault_secret.this[k].value : v.value
    )
  }

  # Secrets split by scope.
  repository_secrets   = { for k, v in var.secrets : k => v if v.scope == "repository" }
  organization_secrets = { for k, v in var.secrets : k => v if v.scope == "organization" }
  environment_secrets  = { for k, v in var.secrets : k => v if v.scope == "environment" }

  # Variables split by scope.
  repository_variables   = { for k, v in var.variables : k => v if v.scope == "repository" }
  organization_variables = { for k, v in var.variables : k => v if v.scope == "organization" }
  environment_variables  = { for k, v in var.variables : k => v if v.scope == "environment" }
}
