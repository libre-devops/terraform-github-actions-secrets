# Complete example

The full surface: repository, environment and (gated) organization scopes, literal values, and the
(gated) Key Vault sync. Set `enable_org_scope` and `enable_key_vault_sync` to exercise those paths.


<!-- BEGIN_TF_DOCS -->
## Example configuration

```hcl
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
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0, < 2.0.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 4.0.0, < 5.0.0 |
| <a name="requirement_github"></a> [github](#requirement\_github) | >= 6.0.0, < 7.0.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_github"></a> [github](#provider\_github) | >= 6.0.0, < 7.0.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_github_actions_secrets"></a> [github\_actions\_secrets](#module\_github\_actions\_secrets) | ../../ | n/a |

## Resources

| Name | Type |
|------|------|
| [github_repository_environment.demo](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/repository_environment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_enable_key_vault_sync"></a> [enable\_key\_vault\_sync](#input\_enable\_key\_vault\_sync) | Also sync a secret from Key Vault (needs key\_vault\_id and kv\_secret\_name). | `bool` | `false` | no |
| <a name="input_enable_org_scope"></a> [enable\_org\_scope](#input\_enable\_org\_scope) | Also manage an organization-scoped secret (needs org admin). | `bool` | `false` | no |
| <a name="input_github_owner"></a> [github\_owner](#input\_github\_owner) | GitHub owner (org or user). | `string` | `"libre-devops"` | no |
| <a name="input_github_token"></a> [github\_token](#input\_github\_token) | GitHub token with rights to set the repo (and, for the org scope, org) Actions config. | `string` | `""` | no |
| <a name="input_key_vault_id"></a> [key\_vault\_id](#input\_key\_vault\_id) | Key Vault id to sync a secret from (when enable\_key\_vault\_sync). | `string` | `""` | no |
| <a name="input_kv_secret_name"></a> [kv\_secret\_name](#input\_kv\_secret\_name) | Key Vault secret name to sync (when enable\_key\_vault\_sync). | `string` | `""` | no |
| <a name="input_repository"></a> [repository](#input\_repository) | Repository to manage secrets and variables on. | `string` | `"terraform-github-actions-secrets"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_secret_names"></a> [secret\_names](#output\_secret\_names) | Managed secret names by scope. |
| <a name="output_synced_from_key_vault"></a> [synced\_from\_key\_vault](#output\_synced\_from\_key\_vault) | Logical keys synced from Key Vault. |
| <a name="output_variable_names"></a> [variable\_names](#output\_variable\_names) | Managed variable names by scope. |
<!-- END_TF_DOCS -->
