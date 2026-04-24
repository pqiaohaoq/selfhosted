# Default target
.DEFAULT_GOAL := help

.PHONY: init up down logs vaultwarden-enable-signup vaultwarden-disable-signup

# Help
help:
	@echo "Available commands:"
	@echo "  make init                      - Initialize environment (first run)"
	@echo "  make up                        - Start all services"
	@echo "  make down                      - Stop all services"
	@echo "  make logs                      - View logs"
	@echo "  make vaultwarden-enable-signup  - Temporarily enable user registration"
	@echo "  make vaultwarden-disable-signup - Disable user registration"

# Initialize environment
init: .env.vaultwarden
	@echo "Environment initialized"

# Copy Vaultwarden config from template
.env.vaultwarden: .env.vaultwarden.template
	@if [ ! -f .env.vaultwarden ]; then \
		cp .env.vaultwarden.template .env.vaultwarden; \
		echo ".env.vaultwarden created"; \
	fi

# Start services
up: init
	@# Step 1: Start postgres first
	@docker compose --env-file .env --env-file .env.vaultwarden up -d postgres
	@echo "Waiting for postgres to be ready..."
	@until docker compose --env-file .env --env-file .env.vaultwarden exec -T postgres pg_isready -U postgres >/dev/null 2>&1; do sleep 1; done
	@# Step 2: Create databases
	@docker compose --env-file .env --env-file .env.vaultwarden exec -T postgres psql -U postgres -c "CREATE DATABASE vaultwarden;" >/dev/null 2>&1 || true
	@# Step 3: Start remaining services
	@docker compose --env-file .env --env-file .env.vaultwarden up -d
	@echo "Vaultwarden started (Traefik reverse proxy)"
	@echo "   - Web UI: https://vaultwarden.$(shell grep DOMAIN= .env | cut -d= -f2)"
	@echo ""
	@echo "First user setup:"
	@echo "   1. make vaultwarden-enable-signup  (enable registration)"
	@echo "   2. Visit https://vaultwarden.$(shell grep DOMAIN= .env | cut -d= -f2) to create account"
	@echo "   3. make vaultwarden-disable-signup (disable registration)"

# Stop services
down:
	docker compose --env-file .env --env-file .env.vaultwarden down

# View logs
logs:
	docker compose --env-file .env --env-file .env.vaultwarden logs -f

# Temporarily enable signup (for first user creation)
vaultwarden-enable-signup: .env.vaultwarden
	@sed -i "s/VAULTWARDEN_SIGNUPS_ALLOWED=.*/VAULTWARDEN_SIGNUPS_ALLOWED=true/" .env.vaultwarden
	@echo "User registration enabled"
	@docker compose --env-file .env --env-file .env.vaultwarden up -d vaultwarden
	@echo "Service restarted, run make vaultwarden-disable-signup after creating account"

# Disable signup
vaultwarden-disable-signup: .env.vaultwarden
	@sed -i "s/VAULTWARDEN_SIGNUPS_ALLOWED=.*/VAULTWARDEN_SIGNUPS_ALLOWED=false/" .env.vaultwarden
	@echo "User registration disabled"
	@docker compose --env-file .env --env-file .env.vaultwarden up -d vaultwarden
