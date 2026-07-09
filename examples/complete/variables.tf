variable "github_owner" {
  description = "GitHub owner (org or user)."
  type        = string
  default     = "libre-devops"
}

variable "github_token" {
  description = "GitHub token with rights to set the repo (and, for the org scope, org) Actions config."
  type        = string
  sensitive   = true
  default     = ""
}

variable "repository" {
  description = "Repository to manage secrets and variables on."
  type        = string
  default     = "terraform-github-actions-secrets"
}

# Organization secrets need org admin rights, so the org-scope example is off by default.
variable "enable_org_scope" {
  description = "Also manage an organization-scoped secret (needs org admin)."
  type        = bool
  default     = false
}

# The Key Vault sync needs a real vault and secret, so it is off by default.
variable "enable_key_vault_sync" {
  description = "Also sync a secret from Key Vault (needs key_vault_id and kv_secret_name)."
  type        = bool
  default     = false
}

variable "key_vault_id" {
  description = "Key Vault id to sync a secret from (when enable_key_vault_sync)."
  type        = string
  default     = ""
}

variable "kv_secret_name" {
  description = "Key Vault secret name to sync (when enable_key_vault_sync)."
  type        = string
  default     = ""
}
