.PHONY: init validate test plan

init:
	terraform init -backend=false

validate:
	./scripts/validate.sh

test:
	terraform test

plan:
	terraform plan -var-file=terraform.tfvars -out=reliability.tfplan
