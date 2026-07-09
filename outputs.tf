output "secret_names" {
  description = "Managed secret names by logical key and scope (values are never exported)."
  value = merge(
    { for k, v in github_actions_secret.repository : k => { scope = "repository", name = v.secret_name, repository = v.repository } },
    { for k, v in github_actions_organization_secret.this : k => { scope = "organization", name = v.secret_name } },
    { for k, v in github_actions_environment_secret.this : k => { scope = "environment", name = v.secret_name, repository = v.repository, environment = v.environment } },
  )
}

output "variable_names" {
  description = "Managed variable names by logical key and scope."
  value = merge(
    { for k, v in github_actions_variable.repository : k => { scope = "repository", name = v.variable_name, repository = v.repository } },
    { for k, v in github_actions_organization_variable.this : k => { scope = "organization", name = v.variable_name } },
    { for k, v in github_actions_environment_variable.this : k => { scope = "environment", name = v.variable_name, repository = v.repository, environment = v.environment } },
  )
}

output "synced_from_key_vault" {
  description = "Logical keys of secrets whose value was synced from Key Vault."
  value       = keys(local.kv_secrets)
}
