# Minimal example

The smallest valid call: one repository secret and one repository variable from literal values.


<!-- BEGIN_TF_DOCS -->
## Example configuration

```hcl
# Smallest valid call: one repository secret (literal value) and one repository variable.
module "github_actions_secrets" {
  source = "../../"

  secrets = {
    "DEMO_SECRET" = {
      repository = var.repository
      value      = var.demo_secret_value
    }
  }

  variables = {
    "DEMO_VARIABLE" = {
      repository = var.repository
      value      = "hello-from-terraform"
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

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_github_actions_secrets"></a> [github\_actions\_secrets](#module\_github\_actions\_secrets) | ../../ | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_demo_secret_value"></a> [demo\_secret\_value](#input\_demo\_secret\_value) | A demo secret value. | `string` | `"change-me"` | no |
| <a name="input_github_owner"></a> [github\_owner](#input\_github\_owner) | GitHub owner (org or user). | `string` | `"libre-devops"` | no |
| <a name="input_github_token"></a> [github\_token](#input\_github\_token) | GitHub token with rights to set the repo's Actions secrets and variables. | `string` | `""` | no |
| <a name="input_repository"></a> [repository](#input\_repository) | Repository to set the secret and variable on. | `string` | `"terraform-github-actions-secrets"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_secret_names"></a> [secret\_names](#output\_secret\_names) | Managed secret names. |
| <a name="output_variable_names"></a> [variable\_names](#output\_variable\_names) | Managed variable names. |
<!-- END_TF_DOCS -->
