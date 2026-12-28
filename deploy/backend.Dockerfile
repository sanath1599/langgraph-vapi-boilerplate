FROM node:22-slim
RUN apt-get update && apt-get install -y --no-install-recommends openssl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY backend/package.json backend/package-lock.json ./
COPY backend/prisma ./prisma
RUN npm ci
COPY backend/ ./
RUN npm run build && mkdir -p /data && chown -R node:node /data /app
ENV NODE_ENV=production PORT=4000 DATABASE_URL=file:/data/appointments.db
COPY deploy/start-backend.sh /start.sh
USER node
VOLUME /data
EXPOSE 4000
# the API answers 401 without a key: that still means it is up
HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --start-interval=1s \
  CMD ["node", "-e", "fetch('http://127.0.0.1:4000/organizations').then(r=>process.exit(r.status===401?0:1),()=>process.exit(1))"]
CMD ["sh", "/start.sh"]
