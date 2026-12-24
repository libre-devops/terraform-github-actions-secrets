# The secure default of this module's organisation secrets. In an HCP Terraform or Terraform Enterprise policy
# set it checks every github_actions_organization_secret in a plan, whichever module or resource block
# it comes from.
policy {
  required_providers {
    github = {
      source  = "integrations/github"
      version = ">= 6.0.0, < 7.0.0"
    }
  }
}

resource_policy "github_actions_organization_secret" "not_for_every_repository" {
  enforcement_level = "advisory"

  enforce {
    condition     = attrs.visibility == "private" || attrs.visibility == "selected"
    error_message = "Set visibility to private or selected, so that public repositories do not get the secret unless somebody names them. Ignore this if every repository in the organisation is meant to have it."
  }
}
