# syntax=docker/dockerfile:1

# Build stage: pinned Maven and JDK 25.
FROM maven:3.9.16-eclipse-temurin-25 AS build
WORKDIR /build

# Cache dependencies before copying sources.
COPY pom.xml .
RUN mvn -B -ntp -q dependency:go-offline

COPY src ./src
# Tests run in CI; the image build only packages the verified code.
RUN mvn -B -ntp -q -DskipTests package

# Runtime stage: JRE 25 only, non-root user.
FROM eclipse-temurin:25-jre-noble
RUN useradd --system --uid 10001 --create-home appuser
WORKDIR /app
COPY --from=build /build/target/crm-api-*.jar /app/app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]
