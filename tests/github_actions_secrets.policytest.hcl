policytest {
  targets = ["github_actions_secrets.policy.hcl"]
}

# What the module builds when only the required inputs are given.
resource "github_actions_organization_secret" "module_defaults" {
  attrs = {
    visibility = "private"
  }
}

resource "github_actions_organization_secret" "selected_repositories" {
  attrs = {
    visibility = "selected"
  }
}

resource "github_actions_organization_secret" "every_repository" {
  expect_failure = true
  attrs = {
    visibility = "all"
  }
}
