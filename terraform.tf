terraform {
  required_version = ">= 1.17.0, < 2.0.0"

  required_providers {
    github = {
      source  = "integrations/github"
      version = ">= 6.0.0, < 7.0.0"
    }
    # Used only to read the source values for Key Vault backed secrets (var.secrets entries that set
    # key_vault_id). Callers that never use the Key Vault source still configure a bare azurerm
    # provider, but no Azure call is made unless a Key Vault backed secret is present.
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.0.0, < 6.0.0"
    }
  }
}
