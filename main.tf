resource "github_repository" "api" {
  name        = "this-repository-was-created-by-terraform"
  description = "This repository was created by terraform."

  visibility = "private"
  auto_init  = true
}
