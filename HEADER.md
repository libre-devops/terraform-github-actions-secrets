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
