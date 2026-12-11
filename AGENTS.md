# Repository guide

## Layout

- `bootstrap/` is the Terraform root. It creates the Entra app registration, service principal, and federated identity credential for GitHub Actions OIDC, plus Azure Storage for Terraform state, an Entra security group, and role assignments.
- Bootstrap inputs live in `bootstrap/environments/{dev,quality,production}.tfvars` and are ignored by Git. Dev uses `bootstrap/terraform.tfstate`, while quality and production have separate local state files in `bootstrap/environments/`.

## Commands and verification

- Run `make help` from the repository root. Use `make fmt-check` and `make bootstrap-validate` for local Terraform checks.
- `make bootstrap-plan`, `make bootstrap`, and `make bootstrap-destroy` accept `ENV=dev`, `ENV=quality`, or `ENV=production` and default to dev.
- `make bootstrap` displays a speculative plan, then runs `terraform apply -auto-approve` to create and apply a fresh plan. `make bootstrap-destroy` destroys the selected environment's bootstrap resources. Use `make bootstrap-plan` for previews.

## Operational constraints

- The bootstrap federated credential matches the default immutable GitHub OIDC subject for `main` using the owner and repository names and numeric IDs. GitHub must emit that exact subject. Pull-request jobs present a different subject.
- Keep generated Terraform directories, state, and plans out of commits. Do not add credentials or backend secrets to Terraform variable files.
