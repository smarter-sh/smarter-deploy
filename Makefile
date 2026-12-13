SHELL := /bin/bash

# scaffold .env from .env.example.
ifeq ("$(wildcard .env)","")
    $(shell cp .env.example .env)
endif

# add a Fernet key to .env if it has none. The key encrypts Smarter Secrets, such as the LLM providers'
# API keys. Every process must share it: without one, each generates its own, and can't decrypt the others'.
ifeq ($(shell grep -E '^SMARTER_PLATFORM_FERNET_ENCRYPTION_KEY=.' .env | grep -v SET-ME),)
    $(shell printf '\nSMARTER_PLATFORM_FERNET_ENCRYPTION_KEY=%s\n' "$$(openssl rand -base64 32 | tr '+/' '-_')" >> .env)
endif

# the folder of the LLM providers' API keys, which docker-compose.yml mounts. Docker would otherwise create
# it, owned by root on Linux. See section LLM PROVIDERS AND TOOLS of .env.example.
$(shell mkdir -p bootstrap-secrets)

include .env
export PATH := /usr/local/bin:$(PATH)
export

.PHONY: all init run docker-check docker-shell docker-init docker-run docker-prune helm-update help

# Default target executed when no arguments are given to make.
all: help

# run the web application from Docker
# takes around 30 seconds to complete
run:
	make docker-run

init:
	echo "Initializing Docker..." && \
	make docker-check && \
	docker-compose pull && \
	docker-compose up -d && \
	echo "Initializing Docker..." && \
	docker exec smarter-mariadb bash -c "sleep 20; until echo '\q' | mariadb -u smarter -psmarter; do echo 'Waiting for MariaDB to be ready...'; sleep 10; done" && \
	docker exec smarter-mariadb mariadb -u smarter -psmarter -e 'DROP DATABASE IF EXISTS smarter; CREATE DATABASE smarter CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;' && \
	       docker exec smarter-api bash -c "\
		       python manage.py migrate && \
		       python manage.py initialize_platform" && \
	       echo "Docker and Smarter are initialized." && \
	       docker ps


# ---------------------------------------------------------
# Docker
# ---------------------------------------------------------
docker-check:
	@docker ps >/dev/null 2>&1 || { echo >&2 "This project requires Docker but it's not running.  Aborting."; exit 1; }

docker-shell:
	make docker-check && \
	docker exec -it smarter-api /bin/bash

docker-prune:
	make docker-check && \
	docker-compose down && \
	docker builder prune -a -f && \
	docker image prune -a -f && \
	rm -rf ./mariadb-data && \
	find ./ -name celerybeat-schedule -type f -exec rm -f {} + && \
	docker system prune -a --volumes && \
	docker volume prune -f && \
	docker network prune -f && \
	images=$$(docker images -q) && [ -n "$$images" ] && docker rmi $$images -f || echo "No images to remove"

docker-run:
	make docker-check && \
	docker-compose pull && \
	docker-compose up


help:
	@echo '===================================================================='
	@echo 'init           - Initialize MariaDB and create the smarter database'
	@echo 'run            - Start all Docker containers using docker-compose'
	@echo 'docker-check   - Verify Docker is installed and running'
	@echo 'docker-shell   - Open a shell in the smarter-api container'
	@echo 'docker-prune   - Remove Docker containers, images, and networks'
	@echo 'help           - Show this help menu'
	@echo '===================================================================='


