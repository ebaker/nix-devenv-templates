FROM node:26-alpine AS base
WORKDIR /app
# One source of truth for the pnpm version: devEngines.packageManager in package.json (a range;
# pnpm then switches to the exact version recorded in pnpm-lock.yaml)
COPY package.json ./
RUN npm install -g "pnpm@$(node -p "require('./package.json').devEngines.packageManager.version")"

FROM base AS deps
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

# One-shot job: applies the SQL migrations (compose runs it before the app starts)
FROM deps AS migrate
COPY migrations ./migrations
CMD ["pnpm", "run", "migrate"]

FROM base AS build
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN pnpm run build

FROM node:26-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production PORT=3000 HOSTNAME=0.0.0.0
COPY --from=build /app/.next/standalone ./
COPY --from=build /app/.next/static ./.next/static
COPY --from=build /app/public ./public
USER node
EXPOSE 3000
CMD ["node", "server.js"]
