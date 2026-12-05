ENV_FILE = srcs/.env
COMPOSE = docker compose --env-file $(ENV_FILE) -f srcs/docker-compose.yml

.PHONY: all require-env setup check build up down restart logs ps

all: up

require-env:
	@test -f "$(ENV_FILE)" && test -r "$(ENV_FILE)" && test -s "$(ENV_FILE)" || { \
		printf '%s\n' 'Copy your .env file to srcs/.env before running make.' >&2; \
		exit 1; \
	}

setup: require-env
	./srcs/requirements/tools/setup.sh

check: require-env
	@set -e; . ./$(ENV_FILE); expected="/home/$$LOGIN/data/docker"; \
	actual=$$(docker info --format '{{.DockerRootDir}}'); \
	test "$$actual" = "$$expected" || { echo "Set Docker data-root to $$expected in the VM. See DEV_DOC.md."; exit 1; }

build: check setup
	$(COMPOSE) build

up: build
	$(COMPOSE) up -d --wait --force-recreate --no-build --pull never

down: require-env
	$(COMPOSE) down

restart: setup
	$(COMPOSE) up -d --wait --force-recreate --no-build --pull never

logs: require-env
	$(COMPOSE) logs -f

ps: require-env
	$(COMPOSE) ps
