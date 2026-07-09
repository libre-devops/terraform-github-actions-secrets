# ---------------------------------------------------------------------------------------------------
# GitHub Actions SECRETS, keyed by a stable logical name. One typed surface across the whole scope
# matrix (repository, organization, environment) and two value sources: a literal value, or a Key
# Vault secret the module reads and syncs. Exactly one source per entry.
#
# NOT PRODUCTION GRADE for the secret VALUES: the GitHub provider has no write-only support, so the
# value of every secret is written to Terraform state (only marked sensitive). Keep such state
# local and unshared, or set genuinely sensitive secrets out of band (gh secret set / a helper).
# ---------------------------------------------------------------------------------------------------
variable "secrets" {
  description = <<-DESC
    GitHub Actions secrets to manage, keyed by a stable logical name.
      secret_name  the secret name in GitHub (defaults to the map key).
      scope        repository (default), organization, or environment.
      repository   required for repository and environment scopes.
      environment  required for environment scope.
      visibility   organization scope only: all, private, or selected.
      selected_repository_ids  organization scope with visibility = selected.
      value        a literal value (sensitive). Exactly one of value or key_vault_id.
      key_vault_id + key_vault_secret_name  read the value from a Key Vault secret and sync it
                   (key_vault_secret_name defaults to secret_name). Needs the azurerm provider
                   configured with data-plane access to the vault.
  DESC

  type = map(object({
    secret_name             = optional(string)
    scope                   = optional(string, "repository")
    repository              = optional(string)
    environment             = optional(string)
    visibility              = optional(string)
    selected_repository_ids = optional(list(number))
    value                   = optional(string)
    key_vault_id            = optional(string)
    key_vault_secret_name   = optional(string)
  }))
  default = {}

  # Not marked sensitive at the variable level, because that would taint the map keys and break the
  # per-scope for_each. The secret VALUES are protected at their sinks instead: the Key Vault data
  # source value and the GitHub secret plaintext_value are provider-sensitive, so they are redacted
  # in plan output (though still written to state, see the not-production-grade note above). Pass
  # literal values from sensitive sources in your caller.

  validation {
    condition     = alltrue([for v in values(var.secrets) : contains(["repository", "organization", "environment"], v.scope)])
    error_message = "secrets scope must be one of repository, organization or environment."
  }

  validation {
    condition     = alltrue([for v in values(var.secrets) : (v.value != null) != (v.key_vault_id != null)])
    error_message = "each secret must set exactly one source: value, or key_vault_id (with key_vault_secret_name)."
  }

  validation {
    condition     = alltrue([for v in values(var.secrets) : v.scope == "organization" ? true : v.repository != null])
    error_message = "secrets with repository or environment scope must set repository."
  }

  validation {
    condition     = alltrue([for v in values(var.secrets) : v.scope == "environment" ? v.environment != null : true])
    error_message = "secrets with environment scope must set environment."
  }

  validation {
    condition     = alltrue([for v in values(var.secrets) : v.visibility == null ? true : contains(["all", "private", "selected"], v.visibility)])
    error_message = "secrets visibility (organization scope) must be all, private or selected."
  }
}

# ---------------------------------------------------------------------------------------------------
# GitHub Actions VARIABLES (not sensitive), keyed by a stable logical name. Same scope matrix.
# ---------------------------------------------------------------------------------------------------
variable "variables" {
  description = <<-DESC
    GitHub Actions variables to manage, keyed by a stable logical name.
      variable_name  the variable name in GitHub (defaults to the map key).
      scope          repository (default), organization, or environment.
      repository     required for repository and environment scopes.
      environment    required for environment scope.
      visibility     organization scope only: all, private, or selected.
      selected_repository_ids  organization scope with visibility = selected.
      value          the variable value.
  DESC

  type = map(object({
    variable_name           = optional(string)
    scope                   = optional(string, "repository")
    repository              = optional(string)
    environment             = optional(string)
    visibility              = optional(string)
    selected_repository_ids = optional(list(number))
    value                   = string
  }))
  default = {}

  validation {
    condition     = alltrue([for v in values(var.variables) : contains(["repository", "organization", "environment"], v.scope)])
    error_message = "variables scope must be one of repository, organization or environment."
  }

  validation {
    condition     = alltrue([for v in values(var.variables) : v.scope == "organization" ? true : v.repository != null])
    error_message = "variables with repository or environment scope must set repository."
  }

  validation {
    condition     = alltrue([for v in values(var.variables) : v.scope == "environment" ? v.environment != null : true])
    error_message = "variables with environment scope must set environment."
  }

  validation {
    condition     = alltrue([for v in values(var.variables) : v.visibility == null ? true : contains(["all", "private", "selected"], v.visibility)])
    error_message = "variables visibility (organization scope) must be all, private or selected."
  }
}
