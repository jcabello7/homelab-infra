TF_DIR ?= live/dev/proxmox
BACKEND_CONFIG ?= backend.hcl
LOCK_TIMEOUT ?= 60s
PLAN_FILE ?= tfplan.bin
PLAN_TEXT ?= tfplan.txt

.PHONY: init plan apply show clean

init:
	@if [ -f $(TF_DIR)/$(BACKEND_CONFIG) ]; then \
		tmpfile=$$(mktemp); \
		trap 'rm -f $$tmpfile' EXIT; \
		: $${TF_PG_PASS:?TF_PG_PASS no está definido}; \
		envsubst '$${TF_PG_PASS}' < $(TF_DIR)/$(BACKEND_CONFIG) > $$tmpfile; \
		terraform -chdir=$(TF_DIR) init -input=false -backend-config=$$tmpfile; \
		trap - EXIT; \
		rm -f $$tmpfile; \
	else \
		terraform -chdir=$(TF_DIR) init -input=false; \
	fi

plan: init
	terraform -chdir=$(TF_DIR) plan -lock-timeout=$(LOCK_TIMEOUT) -out=$(PLAN_FILE) -input=false
	terraform -chdir=$(TF_DIR) show -no-color $(PLAN_FILE) > $(TF_DIR)/$(PLAN_TEXT)
	@echo "Revisa $(TF_DIR)/$(PLAN_TEXT)"

apply:
	terraform -chdir=$(TF_DIR) apply -lock-timeout=$(LOCK_TIMEOUT) -input=false $(PLAN_FILE)

show:
	terraform -chdir=$(TF_DIR) show

clean:
	rm -f $(TF_DIR)/$(PLAN_FILE) $(TF_DIR)/$(PLAN_TEXT)
