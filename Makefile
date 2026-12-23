SHELL := /bin/sh

DVWA_DIR ?= ./DVWA
DVWA_REPO := https://github.com/digininja/DVWA.git
SECURITY_LEVEL ?= low
COMPOSE_FILE := $(DVWA_DIR)/compose.yml
OVERRIDE_FILE := $(DVWA_DIR)/compose.override.yml

.PHONY: help check clone configure-env up down reset logs status

help:
	@echo "Targets:"
	@echo "  make up      - Ensure DVWA dir exists, write security override, and start containers"
	@echo "  make down    - Stop containers (keeps DB volume)"
	@echo "  make reset   - Stop containers and remove DB volume"
	@echo "  make logs    - Tail container logs"
	@echo "  make status  - Show compose service status"

check:
	@if [ ! -d "$(DVWA_DIR)" ]; then \
		echo "Directory '$(DVWA_DIR)' not found. Cloning..."; \
		$(MAKE) clone DVWA_DIR="$(DVWA_DIR)"; \
	elif [ ! -f "$(COMPOSE_FILE)" ] && [ ! -f "$(DVWA_DIR)/docker-compose.yml" ]; then \
		echo "Error: '$(DVWA_DIR)' exists, but no Compose file was found inside it." >&2; \
		exit 1; \
	fi
	@docker compose version >/dev/null 2>&1 || { echo "Error: 'docker compose' is not available." >&2; exit 1; }

clone:
	@if [ ! -d "$(DVWA_DIR)" ]; then \
		git clone "$(DVWA_REPO)" "$(DVWA_DIR)"; \
	else \
		echo "'$(DVWA_DIR)' already exists; skipping clone."; \
	fi

configure-env: check
	@printf 'services:\n  dvwa:\n    environment:\n      - DB_SERVER=db\n      - DEFAULT_SECURITY_LEVEL=%s\n' "$(SECURITY_LEVEL)" > "$(OVERRIDE_FILE)"

up: check configure-env
	@cd "$(DVWA_DIR)" && docker compose up -d
	@echo "DVWA should be available at http://localhost:4280/setup.php (default level: $(SECURITY_LEVEL))"

down:
	@test -d "$(DVWA_DIR)" || { echo "Error: '$(DVWA_DIR)' does not exist." >&2; exit 1; }
	@cd "$(DVWA_DIR)" && docker compose down

reset:
	@test -d "$(DVWA_DIR)" || { echo "Error: '$(DVWA_DIR)' does not exist." >&2; exit 1; }
	@cd "$(DVWA_DIR)" && docker compose down -v

logs:
	@test -d "$(DVWA_DIR)" || { echo "Error: '$(DVWA_DIR)' does not exist." >&2; exit 1; }
	@cd "$(DVWA_DIR)" && docker compose logs -f

status:
	@test -d "$(DVWA_DIR)" || { echo "Error: '$(DVWA_DIR)' does not exist." >&2; exit 1; }
	@cd "$(DVWA_DIR)" && docker compose ps