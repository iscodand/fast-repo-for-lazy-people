# fast-repo-for-lazy-people

You're lazy, right?

A Terraform module that provisions a GitHub repository with opinionated, production-ready defaults -- branch protection, squash-only merges, vulnerability alerts, and more -- so you don't have to configure them manually every time.

---

## Table of Contents

- [Problems It Solves](#problems-it-solves)
- [What It Creates](#what-it-creates)
- [Prerequisites](#prerequisites)
- [Setup](#setup)
- [Usage](#usage)
- [Variables Reference](#variables-reference)
- [Security Notes](#security-notes)
- [Limitations and Next Steps](#limitations-and-next-steps)

---

## Problems It Solves

**Repetitive repository setup.** Every new project needs the same baseline: protected main branch, sane merge strategy, vulnerability scanning. Doing this by hand through the GitHub UI is slow and error-prone.

**Inconsistent standards across repos.** When teams create repositories manually, settings drift -- some allow merge commits, some skip branch protection, some forget to enable security alerts. This module enforces a single standard.

**No audit trail for repo configuration.** Changes made through the GitHub UI leave no traceable history. With Terraform, every configuration change lives in version control and goes through code review.

---

## What It Creates

| Resource | Purpose |
|---|---|
| `github_repository` | A public repo with auto-init, issues enabled, squash-merge only |
| `github_branch_protection` | Protects `main` -- requires 1 approving review before merge |
| `github_repository_vulnerability_alerts` | Enables Dependabot vulnerability alerts |

### Repository Defaults

- Visibility: **public**
- Merge strategy: **squash merge only** (merge commits and rebase disabled)
- Branch cleanup: **auto-delete head branches** after merge
- Wiki: disabled
- Projects: disabled

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0
- A GitHub account with a [Personal Access Token](https://github.com/settings/tokens) that has `repo` and `admin:org` scopes
- The GitHub Terraform provider (`integrations/github` ~> 6.0, installed automatically)

---

## Setup

### 1. Clone the repository

```bash
git clone https://github.com/<your-user>/fast-repo-for-lazy-people.git
cd fast-repo-for-lazy-people
```

### 2. Create your variables file

Create a `terraform.tfvars` file (this file is gitignored and will not be committed):

```hcl
github_token           = "ghp_your_personal_access_token"
github_owner           = "your-github-username-or-org"
repository_name        = "my-new-repo"
repository_description = "Short description of the repository"
```

### 3. Initialize Terraform

```bash
terraform init
```

This downloads the GitHub provider and sets up the working directory.

### 4. Preview the changes

```bash
terraform plan
```

Review the output to confirm what will be created.

### 5. Apply

```bash
terraform apply
```

Type `yes` when prompted. Terraform will create the repository, apply branch protection, and enable vulnerability alerts.

---

## Usage

### Creating a different repository

Change the values in `terraform.tfvars` and run `terraform apply` again. Note that this will **replace** the previously managed repository -- Terraform tracks state, so changing the name creates a new repo and destroys the old one.

### Destroying the repository

```bash
terraform destroy
```

This removes all resources managed by this configuration from GitHub.

### Checking current state

```bash
terraform show
```

---

## Variables Reference

| Variable | Type | Sensitive | Description |
|---|---|---|---|
| `github_token` | `string` | Yes | GitHub Personal Access Token with repo permissions |
| `github_owner` | `string` | No | GitHub username or organization that owns the repo |
| `repository_name` | `string` | No | Name of the repository to create |
| `repository_description` | `string` | No | Short description shown on the repository page |

---

## Security Notes

- **Never commit `terraform.tfvars`**. It contains your GitHub token. The `.gitignore` already excludes `*.tfvars` files -- do not override this.
- **Never commit `terraform.tfstate`**. It may contain sensitive values in plaintext. The `.gitignore` excludes `*.tfstate` files.
- **Rotate tokens regularly**. If a token is accidentally exposed, revoke it immediately at [github.com/settings/tokens](https://github.com/settings/tokens).
- For team usage, consider using environment variables (`GITHUB_TOKEN`) or a secrets manager instead of a `.tfvars` file.

---

## Limitations and Next Steps

**Current limitations:**

- Manages a single repository per apply. To manage multiple repos, you would need to refactor with `for_each` or Terraform workspaces.
- The `github_owner` variable is declared but not wired into the provider configuration (the `owner` argument is commented out in `providers.tf`). This means the token owner's account is used by default.
- No remote backend configured -- state is stored locally, which does not scale for teams.
- No outputs defined -- after `terraform apply`, you need to check GitHub or run `terraform show` to get the repository URL.

**Possible improvements:**

- Add `outputs.tf` to expose the repository URL, clone URL, and full name after creation.
- Enable the `owner` variable in the provider to support organization-level repos.
- Add a remote backend (S3, GCS, or Terraform Cloud) for shared state management.
- Add support for multiple repositories using `for_each` over a map variable.
- Add optional resources: deploy keys, webhooks, team access, default labels, issue templates.
