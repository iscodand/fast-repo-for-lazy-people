resource "github_repository" "api" {
  name        = var.repository_name
  description = var.repository_description

  visibility = "public"
  auto_init  = true

  has_issues   = true
  has_projects = false
  has_wiki     = false

  delete_branch_on_merge = true

  allow_merge_commit = false
  allow_squash_merge = true
  allow_rebase_merge = false
}

resource "github_branch_protection" "main" {
  repository_id = github_repository.api.node_id

  pattern = "main"

  required_pull_request_reviews {
    required_approving_review_count = 1
  }
}

resource "github_repository_vulnerability_alerts" "api" {
  repository = github_repository.api.name
}
