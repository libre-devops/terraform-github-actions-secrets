<!--
  Keep the title and badges OUTSIDE the centered <div>: the Terraform Registry's markdown renderer
  does not parse markdown inside an HTML block, so a # heading or [![badge]] in the div renders as
  literal text on the registry. Only the logo (HTML) goes in the div.
-->
<div align="center">
  <a href="https://libredevops.org">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://libredevops.org/assets/libre-devops-white.png">
      <img alt="Libre DevOps" src="https://libredevops.org/assets/libre-devops-black.png" width="300">
    </picture>
  </a>
</div>

# Terraform GitHub Actions Secrets

Manage GitHub Actions **secrets and variables** across the full scope matrix (repository,
organization, environment) from one typed surface, using the
[integrations/github](https://registry.terraform.io/providers/integrations/github/latest) provider.
Each secret takes its value either as a literal or **synced from an Azure Key Vault secret**, so a
vault can be the source of truth for the values a pipeline needs.

[![CI](https://github.com/libre-devops/terraform-github-actions-secrets/actions/workflows/ci.yml/badge.svg)](https://github.com/libre-devops/terraform-github-actions-secrets/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/libre-devops/terraform-github-actions-secrets?sort=semver&label=release)](https://github.com/libre-devops/terraform-github-actions-secrets/releases/latest)
[![Terraform Registry](https://img.shields.io/badge/registry-libre--devops-7B42BC?logo=terraform&logoColor=white)](https://registry.terraform.io/namespaces/libre-devops)
[![License](https://img.shields.io/github/license/libre-devops/terraform-github-actions-secrets)](./LICENSE)

---

## Not production grade for secret values (read this)

The GitHub provider has **no write-only support** for secrets, so the value of every secret this
module sets is **written to Terraform state** (only marked sensitive; the
[feature request](https://github.com/integrations/terraform-provider-github/issues/3202) is open).
Use it where that is acceptable (local, unshared state), or set genuinely sensitive secrets out of
band (`gh secret set` or a helper) and keep this module for **variables** and non-sensitive config.
Variables are not sensitive and have no such caveat.

## What it does

- **Secrets** and **variables**, each keyed by a stable logical name, routed to the right resource
  by a `scope` field: `repository` (default), `organization`, or `environment`.
- **Two value sources per secret**: a literal `value`, or a Key Vault secret (`key_vault_id` +
  `key_vault_secret_name`) the module reads and syncs. Exactly one per secret.
- Input validation for the scope, the required fields per scope, the organization visibility, and
  the one-source rule.

## Providers

`integrations/github` is the primary provider. `hashicorp/azurerm` is required because the Key Vault
sync reads through it; a caller that never uses the Key Vault source still configures a bare
`azurerm` provider (no Azure call is made unless a Key Vault backed secret is present).

## Examples

- [`examples/minimal`](./examples/minimal) - one repository secret and variable from literals.
- [`examples/complete`](./examples/complete) - repository, environment and (gated) organization
  scopes, plus the (gated) Key Vault sync.

## Terraform policy

[`policies`](./policies) holds [Terraform policies](https://developer.hashicorp.com/terraform/policy) for
the resources this module manages. In an HCP Terraform or Terraform Enterprise policy set they check
every plan, whichever module or resource block a resource comes from.

| Policy | Resource | What it asks for |
|--------|----------|------------------|
| `not_for_every_repository` | `github_actions_organization_secret` | Set visibility to private or selected, so that public repositories do not get the secret unless somebody names them. Ignore this if every repository in the organisation is meant to have it. |

They warn and never stop a run, and the module works the same without them. To use them, copy the
folder at a release tag into the repository behind your policy set, and raise `enforcement_level` on
the ones that should stop a run. They need Terraform 1.17 or later. `just policy` checks them with
[`tfpolicy`](https://developer.hashicorp.com/terraform/policy/install), and the
[Terraform policy standards](https://libredevops.org/docs/documents/terraform-policy-standards) say how
they are written.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.0, < 2.0.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.0.0, < 6.0.0 |
| <a name="requirement_github"></a> [github](#requirement\_github) | >= 6.0.0, < 7.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | >= 5.0.0, < 6.0.0 |
| <a name="provider_github"></a> [github](#provider\_github) | >= 6.0.0, < 7.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [github_actions_environment_secret.this](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/actions_environment_secret) | resource |
| [github_actions_environment_variable.this](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/actions_environment_variable) | resource |
| [github_actions_organization_secret.this](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/actions_organization_secret) | resource |
| [github_actions_organization_variable.this](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/actions_organization_variable) | resource |
| [github_actions_secret.repository](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/actions_secret) | resource |
| [github_actions_variable.repository](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/actions_variable) | resource |
| [azurerm_key_vault_secret.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/key_vault_secret) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_secrets"></a> [secrets](#input\_secrets) | GitHub Actions secrets to manage, keyed by a stable logical name.<br/>  secret\_name  the secret name in GitHub (defaults to the map key).<br/>  scope        repository (default), organization, or environment.<br/>  repository   required for repository and environment scopes.<br/>  environment  required for environment scope.<br/>  visibility   organization scope only: all, private, or selected.<br/>  selected\_repository\_ids  organization scope with visibility = selected.<br/>  value        a literal value (sensitive). Exactly one of value or key\_vault\_id.<br/>  key\_vault\_id + key\_vault\_secret\_name  read the value from a Key Vault secret and sync it<br/>               (key\_vault\_secret\_name defaults to secret\_name). Needs the azurerm provider<br/>               configured with data-plane access to the vault. | <pre>map(object({<br/>    secret_name             = optional(string)<br/>    scope                   = optional(string, "repository")<br/>    repository              = optional(string)<br/>    environment             = optional(string)<br/>    visibility              = optional(string)<br/>    selected_repository_ids = optional(list(number))<br/>    value                   = optional(string)<br/>    key_vault_id            = optional(string)<br/>    key_vault_secret_name   = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_variables"></a> [variables](#input\_variables) | GitHub Actions variables to manage, keyed by a stable logical name.<br/>  variable\_name  the variable name in GitHub (defaults to the map key).<br/>  scope          repository (default), organization, or environment.<br/>  repository     required for repository and environment scopes.<br/>  environment    required for environment scope.<br/>  visibility     organization scope only: all, private, or selected.<br/>  selected\_repository\_ids  organization scope with visibility = selected.<br/>  value          the variable value. | <pre>map(object({<br/>    variable_name           = optional(string)<br/>    scope                   = optional(string, "repository")<br/>    repository              = optional(string)<br/>    environment             = optional(string)<br/>    visibility              = optional(string)<br/>    selected_repository_ids = optional(list(number))<br/>    value                   = string<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_secret_names"></a> [secret\_names](#output\_secret\_names) | Managed secret names by logical key and scope (values are never exported). |
| <a name="output_synced_from_key_vault"></a> [synced\_from\_key\_vault](#output\_synced\_from\_key\_vault) | Logical keys of secrets whose value was synced from Key Vault. |
| <a name="output_variable_names"></a> [variable\_names](#output\_variable\_names) | Managed variable names by logical key and scope. |
<!-- END_TF_DOCS -->
