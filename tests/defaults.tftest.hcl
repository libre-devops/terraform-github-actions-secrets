# Plan-time tests. Both providers are mocked, so no GitHub token and no Azure credentials are
# needed: terraform init -backend=false && terraform test
#
# The azurerm Key Vault secret data source is mocked to return a fixed value so the sync path can be
# asserted without a real vault.

mock_provider "github" {}

mock_provider "azurerm" {
  mock_data "azurerm_key_vault_secret" {
    defaults = {
      value = "mocked-secret-value"
    }
  }
}

# Each scope routes to its own resource, for both secrets and variables.
run "scope_routing" {
  command = plan

  variables {
    secrets = {
      REPO_SECRET = { repository = "demo", value = "a" }
      ORG_SECRET  = { scope = "organization", visibility = "private", value = "b" }
      ENV_SECRET  = { scope = "environment", repository = "demo", environment = "prod", value = "c" }
    }
    variables = {
      REPO_VAR = { repository = "demo", value = "x" }
      ORG_VAR  = { scope = "organization", visibility = "all", value = "y" }
      ENV_VAR  = { scope = "environment", repository = "demo", environment = "prod", value = "z" }
    }
  }

  assert {
    condition     = length(github_actions_secret.repository) == 1 && length(github_actions_organization_secret.this) == 1 && length(github_actions_environment_secret.this) == 1
    error_message = "One secret per scope should route to the matching resource."
  }

  assert {
    condition     = length(github_actions_variable.repository) == 1 && length(github_actions_organization_variable.this) == 1 && length(github_actions_environment_variable.this) == 1
    error_message = "One variable per scope should route to the matching resource."
  }

  assert {
    condition     = github_actions_secret.repository["REPO_SECRET"].secret_name == "REPO_SECRET"
    error_message = "secret_name should default to the map key."
  }

  assert {
    condition     = github_actions_environment_secret.this["ENV_SECRET"].environment == "prod"
    error_message = "The environment secret should carry its environment."
  }
}

# A Key Vault backed secret: the value comes from the (mocked) data source and the key is reported
# as synced.
run "key_vault_sync" {
  command = plan

  variables {
    secrets = {
      SYNCED = {
        repository            = "demo"
        key_vault_id          = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.KeyVault/vaults/kv"
        key_vault_secret_name = "source-secret"
      }
    }
  }

  assert {
    condition     = length(data.azurerm_key_vault_secret.this) == 1
    error_message = "A secret with key_vault_id should read one Key Vault secret."
  }

  assert {
    condition     = github_actions_secret.repository["SYNCED"].value == "mocked-secret-value"
    error_message = "The synced secret's value should come from the Key Vault data source."
  }

  assert {
    condition     = contains(output.synced_from_key_vault, "SYNCED")
    error_message = "The synced secret's key should be reported in synced_from_key_vault."
  }
}

# A secret must set exactly one source (value XOR key_vault_id).
run "reject_two_sources" {
  command = plan

  variables {
    secrets = {
      BAD = { repository = "demo", value = "a", key_vault_id = "/subscriptions/x/resourceGroups/rg/providers/Microsoft.KeyVault/vaults/kv" }
    }
  }

  expect_failures = [var.secrets]
}

# An environment-scoped secret must set environment.
run "reject_env_without_environment" {
  command = plan

  variables {
    secrets = {
      BAD = { scope = "environment", repository = "demo", value = "a" }
    }
  }

  expect_failures = [var.secrets]
}
