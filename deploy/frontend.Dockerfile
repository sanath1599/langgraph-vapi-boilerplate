FROM node:22-slim AS build
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
# Public values, compiled into the page.
ARG VITE_API_BASE
ARG VITE_LLM_SERVER_URL
ARG VITE_DEFAULT_CALLER
RUN npm run build

FROM caddy:2.11.9
COPY deploy/frontend.Caddyfile /etc/caddy/Caddyfile
COPY --from=build /app/dist /srv
HEALTHCHECK --interval=30s --timeout=5s --start-interval=1s --start-period=10s CMD ["wget", "-q", "-O", "/dev/null", "http://127.0.0.1:8080/"]
