SHELL := /usr/bin/env bash
TG := TG_TF_PATH=tofu terragrunt

.PHONY: fmt check modules-validate dev-plan prod-plan dev-graph prod-graph

fmt:
	tofu fmt -recursive modules
	$(TG) hcl fmt

check:
	./scripts/validate.sh

modules-validate:
	./scripts/validate-modules.sh

dev-plan:
	cd live/dev/us-east-1 && $(TG) run --all plan

prod-plan:
	cd live/prod/us-east-1 && $(TG) run --all plan

dev-graph:
	cd live/dev/us-east-1 && $(TG) dag graph

prod-graph:
	cd live/prod/us-east-1 && $(TG) dag graph
