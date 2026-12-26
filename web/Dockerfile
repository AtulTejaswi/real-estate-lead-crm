# syntax=docker/dockerfile:1

# Build stage: pinned Node.js 26.
FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /build

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

# Runtime stage: unprivileged nginx on port 8080 (non-root).
FROM nginxinc/nginx-unprivileged:alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e
# Upgrade all OS packages to their latest patched versions (fixes base-image CVEs).
USER root
RUN apk upgrade --no-cache
# The image's nginx user is UID 101; state it explicitly and never run as root.
USER 101
COPY --from=build /build/dist /usr/share/nginx/html
EXPOSE 8080
# The server block is mounted at /etc/nginx/conf.d/default.conf (see infra/nginx).
