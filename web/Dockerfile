# syntax=docker/dockerfile:1

# Build stage: pinned Node.js 26.
FROM node:26.15.1-alpine AS build
WORKDIR /build

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

# Runtime stage: unprivileged nginx on port 8080 (non-root).
FROM nginxinc/nginx-unprivileged:alpine
# Upgrade all OS packages to their latest patched versions (fixes base-image CVEs).
USER root
RUN apk update && apk upgrade --no-cache && rm -rf /var/cache/apk/*
# The image's nginx user is UID 101; state it explicitly and never run as root.
USER 101
COPY --from=build /build/dist /usr/share/nginx/html
EXPOSE 8080
# The server block is mounted at /etc/nginx/conf.d/default.conf (see infra/nginx).
