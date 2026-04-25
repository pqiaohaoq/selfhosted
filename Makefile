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
init: .env
	@echo "Environment initialized"

.env: .env.template
	@if [ ! -f .env ]; then \
		cp .env.template .env; \
		echo ".env created"; \
	fi

# Start services
up: init
	@# Step 1: Start postgres first
	@docker compose up -d postgres
	@echo "Waiting for postgres to be ready..."
	@until docker compose exec -T postgres pg_isready -U postgres >/dev/null 2>&1; do sleep 1; done
	@# Step 2: Create databases
	@docker compose exec -T postgres psql -U postgres -c "CREATE DATABASE vaultwarden;" >/dev/null 2>&1 || true
	@docker compose exec -T postgres psql -U postgres -c "CREATE DATABASE miniflux;" >/dev/null 2>&1 || true
	@docker compose exec -T postgres psql -U postgres -c "CREATE DATABASE kaneo;" >/dev/null 2>&1 || true
	@# Step 3: Start remaining services
	@docker compose up -d
	@echo "Minflux started (Traefik reverse proxy)"
	@echo "   - Web UI: https://miniflux.$(shell grep DOMAIN= .env | cut -d= -f2)"
	@echo ""
	@echo ""
	@echo "Kaneo started (Traefik reverse proxy)"
	@echo "   - Web UI: https://kaneo.$(shell grep DOMAIN= .env | cut -d= -f2)"
	@echo ""
	@echo ""
	@echo "Vaultwarden started (Traefik reverse proxy)"
	@echo "   - Web UI: https://vaultwarden.$(shell grep DOMAIN= .env | cut -d= -f2)"
	@echo ""
	@echo "First user setup:"
	@echo "   1. make vaultwarden-enable-signup  (enable registration)"
	@echo "   2. Visit https://vaultwarden.$(shell grep DOMAIN= .env | cut -d= -f2) to create account"
	@echo "   3. make vaultwarden-disable-signup (disable registration)"

# Stop services
down:
	docker compose down

# View logs
logs:
	docker compose logs -f

# Temporarily enable signup (for first user creation)
vaultwarden-enable-signup: .env
	@sed -i "s/VAULTWARDEN_SIGNUPS_ALLOWED=.*/VAULTWARDEN_SIGNUPS_ALLOWED=true/" .env
	@echo "User registration enabled"
	@docker compose up -d vaultwarden
	@echo "Service restarted, run make vaultwarden-disable-signup after creating account"

# Disable signup
vaultwarden-disable-signup: .env
	@sed -i "s/VAULTWARDEN_SIGNUPS_ALLOWED=.*/VAULTWARDEN_SIGNUPS_ALLOWED=false/" .env
	@echo "User registration disabled"
	@docker compose up -d vaultwarden
