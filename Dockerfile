# Fronted dev server
FROM node:24 as fe-dev-server

WORKDIR /app
COPY client/package*.json .
RUN npm ci
COPY client/public/ ./public
COPY client/src/ ./src
COPY client/.eslintrc.cjs ./
COPY client/index.html ./
COPY client/vite.config.js ./

CMD [ "npm", "run", "dev" ]


# Build frontend app
FROM fe-dev-server AS fe-builder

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
COPY --from=fe-builder app/dist/ ./src/static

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
FROM node:24-slim AS final

WORKDIR /app

# Make sure tests pass
COPY --from=test-runner /app/tests.txt /tmp

COPY --from=prod-deps /app/node_modules ./node_modules/
COPY --from=dev /app/src ./src/
COPY backend/package.json .

# copy client static files
COPY --from=fe-builder app/dist/ ./src/static

EXPOSE 3000

CMD [ "node", "src/index.js" ]