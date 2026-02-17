FROM node:20-alpine AS build

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY models ./models
COPY server.js ./


CMD ["node", "server.js"]
