MVN := cd backend && sh ./mvnw -B -Dspring.docker.compose.enabled=false
IMAGE := ghcr.io/leeeaaaaaa/grade-compass/backend
GITHUB_SHA ?= local
VERSION := $(IMAGE):$(GITHUB_SHA)
COMPOSE := docker compose -f deploy/compose.yaml
CURL := curl -fsS --retry 12 --retry-delay 2 --retry-connrefused --max-time 10

.PHONY: setup install-frontend install-backend services
.PHONY: test build-backend checkstyle pmd spotbugs linting
.PHONY: test-frontend build-frontend eslint fix fix-frontend

# Lokale Installation
setup:
	$(MAKE) services
	$(MAKE) install-frontend
	$(MAKE) install-backend
	@echo "Setup erfolgreich abgeschlossen!"

# PostgreSQL und SonarQube starten
services:
	docker compose -f backend/compose.yaml up -d --wait postgres
	docker compose -f local/compose.yaml up -d sonarqube

# Frontend installieren
install-frontend:
	cd frontend && npm ci

# Backend installieren
install-backend:
	$(MVN) clean install -DskipTests

# Backend Tests
test:
	$(MVN) test

# Backend Build
build-backend:
	$(MVN) clean package -DskipTests

# Codequalität
checkstyle:
	$(MVN) checkstyle:check

pmd:
	$(MVN) compile pmd:check

spotbugs:
	$(MVN) compile spotbugs:check

linting: checkstyle pmd spotbugs eslint

# Alle lokalen Checks
.PHONY: check
check: test test-frontend build-frontend build-backend linting

fix: fix-frontend

fix-frontend:
	cd frontend && npm run lint -- --fix
