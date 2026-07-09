output "secret_names" {
  description = "Managed secret names by scope."
  value       = module.github_actions_secrets.secret_names
}

output "variable_names" {
  description = "Managed variable names by scope."
  value       = module.github_actions_secrets.variable_names
}

output "synced_from_key_vault" {
  description = "Logical keys synced from Key Vault."
  value       = module.github_actions_secrets.synced_from_key_vault
}
