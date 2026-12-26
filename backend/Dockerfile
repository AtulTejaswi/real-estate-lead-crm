# syntax=docker/dockerfile:1

# Build stage: pinned Maven and JDK 25.
FROM maven:3.9.16-eclipse-temurin-25 AS build
WORKDIR /build

# .mvn/jvm.config exports the JDK modules that Error Prone needs during compilation.
COPY .mvn .mvn
COPY pom.xml .
COPY src ./src

# Tests run in CI; the image build only compiles and packages the verified code.
# The cache mount keeps downloaded dependencies between builds without adding them to the image.
RUN --mount=type=cache,target=/root/.m2 mvn -B -ntp -q -DskipTests package

# Runtime stage: JRE 25 only, non-root user.
FROM eclipse-temurin:25-jre-noble
RUN useradd --system --uid 10001 --create-home appuser \
    && mkdir -p /data/files \
    && chown appuser:appuser /data/files \
    && apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /build/target/crm-api-*.jar /app/app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-Duser.timezone=UTC", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]
