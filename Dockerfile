# Build frontend app
FROM node:24 AS fe-builder

WORKDIR /app
COPY client/package*.json .
RUN npm ci
COPY client/public/ client/src/ .eslintrc.cjs index.html vite.config.js ./

RUN npm run lint
RUN npm run build


# Backend dev
FROM node:24 AS dev

WORKDIR /app

COPY backend/package*.json .

RUN npm ci

COPY backend/src/ ./src/
COPY backend/spec/ ./spec/

# copy client static files
COPY client/dist/ ./src/static

EXPOSE 3000

CMD [ "npm", "run", "dev" ]


# Run tests
FROM dev AS test-runner
WORKDIR /app
RUN npm run test
RUN touch tests.txt


# Prod dependencies
FROM node:24 AS prod-deps

WORKDIR /app
COPY backend/package*.json .
RUN npm ci --omit=dev 


# Final build
FROM node:24-slim AS prd

WORKDIR /app

# Make sure tests pass
COPY --from=test-runner /app/tests.txt /tmp

COPY --from=prod-deps /app/node_modules ./node_modules/
COPY --from=dev /app/src ./src/
COPY backend/package.json .

# copy client static files
COPY client/dist/ ./src/static

EXPOSE 3000

CMD [ "node", "src/index.js" ]