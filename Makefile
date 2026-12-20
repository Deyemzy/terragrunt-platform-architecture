SHELL := /usr/bin/env bash
TG := TG_TF_PATH=tofu terragrunt

.PHONY: fmt check modules-validate dev-plan prod-plan dev-graph prod-graph

# Rewrite formatting in place.
fmt:
	tofu fmt -recursive modules
	$(TG) hcl fmt

# Same checks CI runs.
check:
	./scripts/validate.sh

modules-validate:
	./scripts/validate-modules.sh

# Plan every unit in an environment, in dependency order.
dev-plan:
	cd live/dev/us-east-1 && $(TG) run --all plan

prod-plan:
	cd live/prod/us-east-1 && $(TG) run --all plan

# Print the unit dependency graph.
dev-graph:
	cd live/dev/us-east-1 && $(TG) dag graph

prod-graph:
	cd live/prod/us-east-1 && $(TG) dag graph
