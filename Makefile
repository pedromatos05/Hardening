# Run from the repo root on Linux or inside WSL. Windows setup: docs/setup-windows.md
TOPO   := lab/ainoc.clab.yml
IMAGE  := ainoc/netnode:0.1
CLAB   ?= sudo containerlab
DOCKER ?= docker

.DEFAULT_GOAL := help
.PHONY: help image up down inspect smoke harden smoke-hardened servers servers-down

help: ## List targets
	@grep -E '^[a-zA-Z_%-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-15s %s\n", $$1, $$2}'

image: ## Build the network node image
	$(DOCKER) build -t $(IMAGE) lab/images/netnode

up: image ## Build the image and (re)deploy the lab
	$(CLAB) deploy -t $(TOPO) --reconfigure

down: ## Destroy the lab and remove its working directory
	$(CLAB) destroy -t $(TOPO) --cleanup

inspect: ## Show nodes, state and management IPs
	$(CLAB) inspect -t $(TOPO)

smoke: ## Run the lab health checks
	bash lab/scripts/smoke-test.sh

harden: ## Harden every node with Ansible (run after make up)
	cd ansible && LC_ALL=C.UTF-8 ansible-playbook hardening.yml

smoke-hardened: ## Run the health checks after make harden
	HARDENED=1 bash lab/scripts/smoke-test.sh

servers: ## Create the Zabbix and Wazuh servers with Terraform (lab must be up)
	cd terraform && terraform init -input=false && terraform apply

servers-down: ## Remove the servers created by Terraform
	cd terraform && terraform destroy

cli-%: ## Router CLI (vtysh) on a node, e.g. make cli-r1
	$(DOCKER) exec -it clab-ainoc-$* vtysh

sh-%: ## Linux shell on a node, e.g. make sh-fw1
	$(DOCKER) exec -it clab-ainoc-$* bash
