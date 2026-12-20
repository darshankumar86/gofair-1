FROM node:24-slim

WORKDIR /app

# Install backend dependencies
COPY backend/package*.json ./backend/
RUN npm --prefix backend ci --omit=dev || npm --prefix backend install --omit=dev

# Install frontend dependencies and build production bundle
COPY frontend/package*.json ./frontend/
RUN npm --prefix frontend ci || npm --prefix frontend install
COPY frontend ./frontend
RUN npm --prefix frontend run build

# Copy backend source
COPY backend ./backend

ENV NODE_ENV=production
ENV SERVE_STATIC=1
ENV PORT=4000

EXPOSE 4000

CMD ["node", "backend/server.js"]

