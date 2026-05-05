# Default target
.DEFAULT_GOAL := help

.PHONY: init up down logs radicale-up radicale-down radicale-logs vaultwarden-enable-signup vaultwarden-disable-signup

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
	@docker compose exec -T postgres psql -U postgres -c "CREATE DATABASE immich;" >/dev/null 2>&1 || true
	@docker compose exec -T postgres psql -U postgres -d immich -c "CREATE EXTENSION IF NOT EXISTS vectors;" >/dev/null 2>&1 || true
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
	@echo "Rustfs started (Traefik reverse proxy)"
	@echo "   - Web UI: https://rustfs.$(shell grep DOMAIN= .env | cut -d= -f2)"
	@echo ""
	@echo ""
	@echo "Vaultwarden started (Traefik reverse proxy)"
	@echo "   - Web UI: https://vaultwarden.$(shell grep DOMAIN= .env | cut -d= -f2)"
	@echo ""
	@echo ""
	@echo "Radicale started (Traefik reverse proxy)"
	@echo "   - Web UI: https://radicale.$(shell grep DOMAIN= .env | cut -d= -f2)"
	@echo ""
	@echo ""
	@echo "Immich started (Traefik reverse proxy)"
	@echo "   - Web UI: https://immich.$(shell grep DOMAIN= .env | cut -d= -f2)"


# Stop services
down:
	docker compose down

# View logs
logs:
	docker compose logs -f

# Radicale
radicale-up: init
	docker compose up -d radicale

radicale-down:
	docker compose down radicale

radicale-logs:
	docker compose logs -f radicale
