FROM node:24

WORKDIR /app

COPY backend/package*.json backend/

RUN cd backend && npm install

COPY backend/src/  backend/src/

EXPOSE 3000

CMD [ "node", "backend/src/index.js" ]