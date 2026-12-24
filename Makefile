IMAGE ?= ghcr.io/imranfarooq-dev/komras-ai-backend
TAG ?= latest
PORT ?= 8000

.PHONY: help build up down restart logs ps config pull push health clean

help:
	@echo "Targets: build up down restart logs ps config pull push health clean"

build:
	./scripts/build.sh $(IMAGE):$(TAG)

up:
	docker compose up -d --build

down:
	docker compose down

restart:
	docker compose restart api

logs:
	docker compose logs -f api

ps:
	docker compose ps

config:
	docker compose config

pull:
	docker compose pull

push:
	docker push $(IMAGE):$(TAG)

health:
	./scripts/health-check.sh http://127.0.0.1:$(PORT)/health

clean:
	docker compose down -v
