output "secret_names" {
  description = "Managed secret names."
  value       = module.github_actions_secrets.secret_names
}

output "variable_names" {
  description = "Managed variable names."
  value       = module.github_actions_secrets.variable_names
}
