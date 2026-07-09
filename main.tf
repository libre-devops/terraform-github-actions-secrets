# ---------------------------------------------------------------------------------------------------
# The Key Vault sync source: read the value for every Key Vault backed secret. No Azure call is made
# when no secret sets key_vault_id (the for_each is empty).
# ---------------------------------------------------------------------------------------------------
data "azurerm_key_vault_secret" "this" {
  for_each = local.kv_secrets

  name         = coalesce(each.value.key_vault_secret_name, each.value.secret_name, each.key)
  key_vault_id = each.value.key_vault_id
}

# ---------------------------------------------------------------------------------------------------
# Secrets. One resource per scope; the plaintext value is resolved from the literal or the synced
# Key Vault value. The GitHub provider stores the value in state (no write-only support).
# ---------------------------------------------------------------------------------------------------
resource "github_actions_secret" "repository" {
  for_each = local.repository_secrets

  repository  = each.value.repository
  secret_name = coalesce(each.value.secret_name, each.key)
  value       = local.secret_values[each.key]
}

resource "github_actions_organization_secret" "this" {
  for_each = local.organization_secrets

  secret_name             = coalesce(each.value.secret_name, each.key)
  visibility              = coalesce(each.value.visibility, "private")
  selected_repository_ids = each.value.selected_repository_ids
  value                   = local.secret_values[each.key]
}

resource "github_actions_environment_secret" "this" {
  for_each = local.environment_secrets

  repository  = each.value.repository
  environment = each.value.environment
  secret_name = coalesce(each.value.secret_name, each.key)
  value       = local.secret_values[each.key]
}

# ---------------------------------------------------------------------------------------------------
# Variables. Same scope split; values are not sensitive.
# ---------------------------------------------------------------------------------------------------
resource "github_actions_variable" "repository" {
  for_each = local.repository_variables

  repository    = each.value.repository
  variable_name = coalesce(each.value.variable_name, each.key)
  value         = each.value.value
}

resource "github_actions_organization_variable" "this" {
  for_each = local.organization_variables

  variable_name           = coalesce(each.value.variable_name, each.key)
  visibility              = coalesce(each.value.visibility, "private")
  selected_repository_ids = each.value.selected_repository_ids
  value                   = each.value.value
}

resource "github_actions_environment_variable" "this" {
  for_each = local.environment_variables

  repository    = each.value.repository
  environment   = each.value.environment
  variable_name = coalesce(each.value.variable_name, each.key)
  value         = each.value.value
}
