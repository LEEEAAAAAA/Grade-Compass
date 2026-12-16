
test-frontend: install-frontend
	cd frontend && npm test -- --watch=false

build-frontend: install-frontend
	cd frontend && npm run build -- --configuration production

eslint: install-frontend
	cd frontend && npm run lint

# Docker und GraalVM
native-deps:
	sudo apt-get update && sudo apt-get install -y build-essential zlib1g-dev

native:
	$(MVN) -Pnative -DskipTests -Djacoco.skip=true native:compile

image: native
	docker build -t $(VERSION) -t $(IMAGE):latest \
		--label org.opencontainers.image.source=https://github.com/LEEEAAAAAA/Grade-Compass backend

test-image:
	@set -eu; \
	export COMPOSE_PROJECT_NAME="gc-test-$$(openssl rand -hex 8)"; \
	export DB_PASSWORD="$$(openssl rand -hex 24)" BACKEND_PORT=18080 BACKEND_IMAGE=$(VERSION); \
	trap '$(COMPOSE) down --volumes' EXIT; \
	$(COMPOSE) up -d --wait --wait-timeout 100; \
	$(CURL) -o /dev/null http://127.0.0.1:18080/api/subjects

# Veröffentlichung
check-main:
	@test "$$GITHUB_EVENT_NAME" = push && test "$$GITHUB_REF" = refs/heads/main

push: check-main
	@printf '%s' "$$REGISTRY_TOKEN" | docker login ghcr.io -u "$$REGISTRY_USER" --password-stdin
	docker push $(VERSION)
	docker push $(IMAGE):latest

deploy: check-main
	bash ci/deploy.sh $(VERSION)

smoke-test: SHELL := /bin/bash
smoke-test:
	@set -o pipefail; \
	$(CURL) --proto '=https' "$${API_URL%/}/api/subjects" \
		| jq -es 'length == 1 and (.[0] | type == "array")' >/dev/null

build-pages: install-frontend
	@set -eu; cd frontend; \
	backup=$$(mktemp); cp -p src/environments/environment.ts "$$backup"; \
	trap 'mv "$$backup" src/environments/environment.ts' EXIT; \
	node ../ci/pages.mjs; \
	npm run build -- --configuration production --base-href /Grade-Compass/; \
	cp dist/frontend/browser/index.html dist/frontend/browser/404.html
