.DEFAULT_GOAL := help

ifeq ($(OS),Windows_NT)
SHELL := bash.exe
endif

ENV ?= dev
bootstrap_var_file := environments/$(ENV).tfvars
bootstrap_state := $(if $(filter dev,$(ENV)),terraform.tfstate,environments/$(ENV).tfstate)
bootstrap_terraform = TF_WORKSPACE=default terraform -chdir=bootstrap
bootstrap_tf = $(bootstrap_terraform) fmt -recursive && $(bootstrap_terraform)
bootstrap_args = -input=false -var-file="$(bootstrap_var_file)" -state="$(bootstrap_state)"
.PHONY: help fmt-check bootstrap-init bootstrap-validate bootstrap-plan bootstrap bootstrap-destroy

define help_text
Run from the repository root. Bootstrap accepts ENV=dev, quality, or production.

make fmt-check                    Check bootstrap Terraform formatting
make bootstrap-validate           Initialize and validate bootstrap
make bootstrap-plan [ENV=dev]     Preview bootstrap changes
make bootstrap [ENV=dev]          Plan and apply bootstrap (auto-approved)
make bootstrap-destroy [ENV=dev]  Destroy bootstrap (auto-approved)
endef

help:
	@$(info $(help_text))

fmt-check:
	$(bootstrap_terraform) fmt -check -recursive

bootstrap-validate:
	$(bootstrap_tf) init -backend=false -input=false
	$(bootstrap_tf) validate

bootstrap-init:
	@case "$(ENV)" in \
	  dev|quality|production) ;; \
	  *) echo 'ENV must be dev, quality, or production.' >&2; exit 1 ;; \
	esac; \
	if [ ! -f "bootstrap/$(bootstrap_var_file)" ]; then \
	  echo "Create bootstrap/$(bootstrap_var_file) from bootstrap/environments/bootstrap.tfvars.example." >&2; exit 1; \
	fi
	@$(bootstrap_tf) init -input=false

bootstrap-plan: bootstrap-init
	$(bootstrap_tf) plan $(bootstrap_args)

bootstrap: bootstrap-init
	$(bootstrap_tf) plan $(bootstrap_args) && \
	$(bootstrap_tf) apply $(bootstrap_args) -auto-approve

bootstrap-destroy: bootstrap-init
	$(bootstrap_tf) destroy $(bootstrap_args) -auto-approve


