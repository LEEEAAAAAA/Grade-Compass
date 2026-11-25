SONAR_HOST_URL ?= http://localhost:9000
SONAR_NETWORK ?= sonar-net
SONAR_TOKEN ?= squ_6789d000de7605a58164c9e63ef110508c9f7e58

.PHONY: test clean coverage linting
 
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
