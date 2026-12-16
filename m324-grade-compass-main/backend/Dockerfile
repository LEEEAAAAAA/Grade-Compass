# Stufe 1:
FROM eclipse-temurin:25-jdk AS build

WORKDIR /app

COPY .mvn/ .mvn/
COPY mvnw pom.xml ./

RUN sh ./mvnw -B -ntp dependency:go-offline

COPY src/ src/

RUN sh ./mvnw -B -ntp package -DskipTests


# Stufe 2:
FROM eclipse-temurin:25-jre AS runtime

WORKDIR /app

ENV SPRING_DOCKER_COMPOSE_ENABLED=false

COPY --from=build /app/target/*.jar /app/app.jar

USER 10001:10001

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
