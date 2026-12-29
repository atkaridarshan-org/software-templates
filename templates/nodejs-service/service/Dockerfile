# ────────────── Stage 1: install dependencies ──────────────
FROM node:24-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202 AS deps
WORKDIR /app
COPY package.json package-lock.json ./
# mkdir, because npm creates no folder while there are no dependencies
RUN npm ci --omit=dev && mkdir -p node_modules

# ────────────── Stage 2: runtime ──────────────
FROM node:24-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202
WORKDIR /app

# Release version, passed by the platform CI (see ci-workflows: APP_VERSION contract)
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION \
    NODE_ENV=production

COPY --from=deps /app/node_modules ./node_modules
COPY package.json ./
COPY src ./src

# The image's built-in unprivileged user, by number so Kubernetes can verify runAsNonRoot
USER 1000

EXPOSE 8080
# node directly, not npm start: npm does not forward SIGTERM, which slows pod shutdown
CMD ["node", "src/index.js"]
