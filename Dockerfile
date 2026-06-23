FROM node:24 AS dev

WORKDIR /app

COPY package*.json .

RUN npm ci

COPY src/ ./src/
COPY spec/ ./spec/

EXPOSE 3000

CMD [ "npm", "run", "dev" ]


# Prod dependencies
FROM node:24 AS prod-deps

WORKDIR /app
COPY package*.json .
RUN npm ci --omit=dev 


# Final build
FROM node:24-slim AS prd

WORKDIR /app

COPY --from=prod-deps /app/node_modules ./node_modules/
COPY --from=dev /app/src ./src/
COPY package.json .

EXPOSE 3000

CMD [ "node", "src/index.js" ]