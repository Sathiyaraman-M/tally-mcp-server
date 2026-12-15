FROM node:24-bookworm-slim AS build

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --include=dev --ignore-scripts --no-audit --no-fund

COPY tsconfig.json ./
COPY src/ ./src/
RUN npm run build

FROM node:24-bookworm-slim AS runtime

WORKDIR /app
ENV NODE_ENV=production \
    BLOCK_WRITE=1 \
    PORT=3000 \
    MCP_DOMAIN=http://localhost:3000

COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund

COPY --from=build /app/dist/ ./dist/
COPY authorize.html ./

USER node
EXPOSE 3000

# Refuse the upstream fallback password; inject a real value at runtime.
ENTRYPOINT ["sh", "-ec", "if [ -z \"${PASSWORD:-}\" ] || [ \"$PASSWORD\" = password ]; then echo 'Set a non-default PASSWORD for HTTP MCP.' >&2; exit 1; fi; exec node dist/server.mjs"]
