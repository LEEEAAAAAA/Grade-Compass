SONAR_HOST_URL ?= http://localhost:9000
SONAR_NETWORK ?= sonar-net
SONAR_TOKEN ?= squ_6789d000de7605a58164c9e63ef110508c9f7e58

.PHONY: test clean coverage linting docker docker-build-stage docker-clean
 
test:
	cd backend && ./mvnw test
 
clean:
	cd backend && rm -rf target

coverage:
	mvn -f backend/pom.xml test
	mvn -f backend/pom.xml dependency:copy-dependencies -DoutputDirectory=target/dependency
	cd frontend && npx ng test --no-watch --coverage --coverage-reporters lcovonly

linting: coverage
	docker run --rm \
		-e SONAR_HOST_URL="$(SONAR_HOST_URL)" \
		-e SONAR_TOKEN="$(SONAR_TOKEN)" \
		--network $(SONAR_NETWORK) \
		-v .:/usr/src \
		-u $$(id -u):$$(id -g) \
		sonarsource/sonar-scanner-cli

docker:
	docker build --progress=plain -t grade-compass-backend:latest backend

docker-build-stage:
	docker build --progress=plain --target build -t grade-compass-backend:build backend

docker-clean:
	@if docker container inspect grade-compass-backend > /dev/null 2>&1; then \
		docker rm -f grade-compass-backend || exit 1; \
	fi
	docker compose -p backend -f backend/compose.yaml down
	@for image in grade-compass-backend:latest grade-compass-backend:build; do \
		if docker image inspect "$$image" > /dev/null 2>&1; then \
			docker image rm "$$image" || exit 1; \
		fi; \
	done
