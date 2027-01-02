FROM node:26-slim AS base
WORKDIR /app
# Package files first, so installs are cached until dependencies change
COPY package.json package-lock.json ./

# ---- Development: all dependencies, restarts when src/ changes ----
FROM base AS development
RUN npm ci
COPY . .
RUN mkdir -p logs && chown node:node logs
USER node
EXPOSE 3000
# Apply pending migrations to the fresh Neon branch, then start in watch mode
CMD ["sh", "-c", "node scripts/migrate.js && exec node --watch src/index.js"]

# ---- Production: runtime dependencies only ----
FROM base AS production
ENV NODE_ENV=production
RUN npm ci --omit=dev
COPY src ./src
COPY drizzle ./drizzle
COPY scripts ./scripts
RUN mkdir -p logs && chown node:node logs
USER node
EXPOSE 3000
# TCP check: Arcjet would block or rate-limit HTTP calls to /health
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD ["node", "-e", "require('net').connect(process.env.PORT||3000,'127.0.0.1').on('connect',()=>process.exit(0)).on('error',()=>process.exit(1))"]
CMD ["node", "src/index.js"]
