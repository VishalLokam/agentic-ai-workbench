# Azure Terraform Bootstrap

The `bootstrap/` Terraform root creates an Entra app registration, service principal, and federated identity credential for GitHub Actions OIDC. It also provisions the `Platform Administrators` Entra security group, Azure Storage for Terraform state, and role assignments.

Bootstrap keeps its own state locally. Dev uses `bootstrap/terraform.tfstate`, while quality and production use `bootstrap/environments/quality.tfstate` and `bootstrap/environments/production.tfstate`.

## Prerequisites

Install Terraform **1.17 or newer**, Azure CLI, and Make with a POSIX-compatible shell (for example, Git Bash on Windows). Sign in with `az login` to the tenant containing your subscription. Your Azure identity needs permissions to create Entra applications, service principals, security groups, resource groups, and storage resources, and to assign roles at subscription scope.

Copy `bootstrap/environments/bootstrap.tfvars.example` to `bootstrap/environments/dev.tfvars`, `bootstrap/environments/quality.tfvars`, or `bootstrap/environments/production.tfvars` and fill in the values. Git ignores these files. Use distinct bootstrap resources for each environment. Storage account names must be globally unique and contain 3–24 lowercase letters or numbers.

Use the GitHub CLI to look up the owner and repository names and numeric IDs. Replace `OWNER/REPO` with your repository and enter the IDs as quoted strings in the variable file.

```sh
gh api repos/OWNER/REPO --jq '{github_owner_name: .owner.login, github_owner_id: (.owner.id | tostring), github_repo_name: .name, github_repo_id: (.id | tostring)}'
```

Keep local state, backups, saved plans, and credentials out of Git and shared logs.

## Bootstrap commands

Run `make help` from the repository root. Bootstrap commands default to `ENV=dev`.
Each bootstrap Terraform command runs `terraform fmt -recursive` first. Use `make fmt-check` to check formatting without changing files.

```sh
make fmt-check
make bootstrap-validate
make bootstrap-plan
make bootstrap-plan ENV=quality
make bootstrap-plan ENV=production
```

`make bootstrap-plan` previews changes. `make bootstrap` displays a speculative plan, then generates and applies a fresh plan without confirmation. `make bootstrap-destroy ENV=quality` destroys the selected environment's bootstrap resources without confirmation, including its state storage.

## GitHub OIDC

The Entra federated credential expects this exact GitHub Actions `sub` claim.

```text
repo:<github_owner_name>@<github_owner_id>/<github_repo_name>@<github_repo_id>:ref:refs/heads/main
```

Use the default subject template and enable immutable subjects in GitHub's OIDC settings if needed. This branch subject applies to jobs on `main` without a GitHub environment. Pull requests and jobs that reference a GitHub environment emit different subjects. [GitHub OIDC reference](https://docs.github.com/en/actions/reference/security/oidc#immutable-subject-claims)

Bootstrap assigns the service principal **Contributor** at subscription scope and **Storage Blob Data Contributor** on the state container.
