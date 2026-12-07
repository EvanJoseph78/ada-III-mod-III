# syntax=docker/dockerfile:1
FROM maven:3.10.2-eclipse-temurin-21-noble AS build
WORKDIR /build

COPY pom.xml ./
COPY src ./src
RUN --mount=type=cache,target=/root/.m2 mvn -B -ntp verify

FROM eclipse-temurin:21-jre-noble
WORKDIR /app

COPY --from=build /build/target/movieflix-*.jar /app/movieflix.jar

USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/movieflix.jar"]
