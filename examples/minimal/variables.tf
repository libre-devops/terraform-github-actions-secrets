variable "github_owner" {
  description = "GitHub owner (org or user)."
  type        = string
  default     = "libre-devops"
}

variable "github_token" {
  description = "GitHub token with rights to set the repo's Actions secrets and variables."
  type        = string
  sensitive   = true
  default     = ""
}

variable "repository" {
  description = "Repository to set the secret and variable on."
  type        = string
  default     = "terraform-github-actions-secrets"
}

variable "demo_secret_value" {
  description = "A demo secret value."
  type        = string
  sensitive   = true
  default     = "change-me"
}
