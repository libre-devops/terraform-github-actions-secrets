# The full surface: repository, environment and (gated) organization scopes, literal values, and
# the Key Vault sync (gated). Gated entries ride through a for/if merge so the types stay unified.
resource "github_repository_environment" "demo" {
  repository  = var.repository
  environment = "demo"
}

locals {
  base_secrets = {
    # Repository scope, literal value.
    "DEMO_REPO_SECRET" = {
      repository = var.repository
      value      = "repo-secret-value"
    }
    # Environment scope, literal value.
    "DEMO_ENV_SECRET" = {
      scope       = "environment"
      repository  = var.repository
      environment = github_repository_environment.demo.environment
      value       = "env-secret-value"
    }
  }

  org_secrets = {
    "DEMO_ORG_SECRET" = {
      scope      = "organization"
      visibility = "private"
      value      = "org-secret-value"
    }
  }

  kv_secrets = {
    "DEMO_SYNCED_SECRET" = {
      repository            = var.repository
      key_vault_id          = var.key_vault_id
      key_vault_secret_name = var.kv_secret_name
    }
  }
}

module "github_actions_secrets" {
  source = "../../"

  secrets = merge(
    local.base_secrets,
    { for k, v in local.org_secrets : k => v if var.enable_org_scope },
    { for k, v in local.kv_secrets : k => v if var.enable_key_vault_sync },
  )

  variables = {
    "DEMO_REPO_VARIABLE" = {
      repository = var.repository
      value      = "repo-variable-value"
    }
    "DEMO_ENV_VARIABLE" = {
      scope       = "environment"
      repository  = var.repository
      environment = github_repository_environment.demo.environment
      value       = "env-variable-value"
    }
  }
}
