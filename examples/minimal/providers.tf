provider "github" {
  owner = var.github_owner
  token = var.github_token
}

# Required by the module (for the Key Vault sync source). This example does not sync from Key Vault,
# so a bare provider is enough; a real github-only run still needs az login / ARM_* for it to init.
provider "azurerm" {
  features {}

  # azurerm 5 registers no resource providers by default, and this example needs none.
  resource_providers_to_register = []
}
