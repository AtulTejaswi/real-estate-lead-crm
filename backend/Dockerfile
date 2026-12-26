# syntax=docker/dockerfile:1

# Build stage: pinned Maven and JDK 25.
FROM maven:3.9.16-eclipse-temurin-25@sha256:93b8a14ea2f412782e4e842651273b4d903e35cc496284f178fbbe2d67d00976 AS build
WORKDIR /build

# .mvn/jvm.config exports the JDK modules that Error Prone needs during compilation.
COPY .mvn .mvn
COPY pom.xml .
COPY src ./src

# Tests run in CI; the image build only compiles and packages the verified code.
# The cache mount keeps downloaded dependencies between builds without adding them to the image.
RUN --mount=type=cache,target=/root/.m2 mvn -B -ntp -q -DskipTests package

# Runtime stage: JRE 25 only, non-root user.
FROM eclipse-temurin:25-jre-noble@sha256:e1f573688f5faf6da5726c0edc3a52bfd8b160f512532ba3aa5a37a79d5c9ffb
RUN useradd --system --uid 10001 --create-home appuser \
    && mkdir -p /data/files \
    && chown appuser:appuser /data/files \
    && apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /build/target/crm-api-*.jar /app/app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-Duser.timezone=UTC", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]
