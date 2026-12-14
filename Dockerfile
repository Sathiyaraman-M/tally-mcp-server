FROM node:24-bookworm-slim

WORKDIR /app
ENV NODE_ENV=production \
    BLOCK_WRITE=1

COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund

# Use the same checked-in entry point as the native desktop setup.
COPY dist/ ./dist/

USER node
ENTRYPOINT ["node", "dist/index.mjs"]