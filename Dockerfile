# Imagem única do CatiForms: PostgreSQL + API + front-end.
#   docker build -t catiforms .

# ---------- Front-end ----------
FROM node:24-trixie-slim AS app
WORKDIR /build
COPY app/package.json app/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY app/ ./
# O caminho do site só é conhecido ao iniciar o container (BASE_PATH).
# O build usa um marcador, que o entrypoint troca pelo valor real.
RUN VITE_BASE_PATH=/__BASE_PATH__/ npm run build

# ---------- API ----------
FROM node:24-trixie-slim AS api
WORKDIR /build
COPY api/package.json api/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY api/ ./
RUN npm run contract:emit && npm run build
# Reinstala só o que é usado em produção (o CLI completo do Prisma passa de 1 GB).
RUN npm ci --omit=dev --no-audit --no-fund

# ---------- Imagem final ----------
FROM postgres:18-trixie
COPY --from=api /usr/local/bin/node /usr/local/bin/node

WORKDIR /app/api
COPY --from=api /build/package.json /build/prisma.config.ts /build/orm-cli.js ./
COPY --from=api /build/node_modules ./node_modules
# O `db update` grava aqui uma cópia do contrato aplicado, por isso o dono é o postgres.
COPY --from=api --chown=postgres:postgres /build/migrations ./migrations
COPY --from=api /build/src/prisma ./src/prisma
COPY --from=api /build/dist ./dist
COPY --from=app /build/dist /app/web-template
COPY deploy/entrypoint.sh /usr/local/bin/catiforms

ENV NODE_ENV=production \
    PORT=80 \
    BASE_PATH="" \
    WEB_DIR=/app/web \
    PRISMA_DISABLE_TELEMETRY=1

EXPOSE 80
# Tudo que precisa ser guardado (banco e segredo do JWT) fica em /var/lib/postgresql,
# que a imagem do Postgres já declara como volume.

# SIGTERM é o que o entrypoint trata (a imagem do Postgres usaria SIGINT).
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --start-interval=2s \
  CMD pg_isready -q -h 127.0.0.1 -U catiforms -d catiforms && node -e "fetch('http://127.0.0.1:' + process.env.PORT).then((r) => process.exit(r.status < 500 ? 0 : 1), () => process.exit(1))"

ENTRYPOINT ["catiforms"]
CMD []
