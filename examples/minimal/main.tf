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
