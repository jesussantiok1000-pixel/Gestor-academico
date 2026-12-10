FROM node:24-bookworm-slim

WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY --chown=node:node backend-sails ./backend-sails
COPY --chown=node:node backend-express ./backend-express
COPY --chown=node:node database ./database
COPY --chown=node:node frontend ./frontend
COPY --chown=node:node scripts ./scripts

USER node
EXPOSE 3000
CMD ["node", "scripts/start.js"]
