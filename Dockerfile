# Estágio 1: Build do Frontend
FROM node:26-alpine AS fe-builder
WORKDIR /app/pkg/web
COPY quickpizza/pkg/web ./

ARG PUBLIC_BACKEND_ENDPOINT=""
ENV PUBLIC_BACKEND_ENDPOINT=${PUBLIC_BACKEND_ENDPOINT}
ARG PUBLIC_BACKEND_WS_ENDPOINT=""
ENV PUBLIC_BACKEND_WS_ENDPOINT=${PUBLIC_BACKEND_WS_ENDPOINT}

RUN npm install && npm run build

# Estágio 2: Build do Backend em Go
FROM golang:1.27-alpine AS builder
WORKDIR /app
COPY quickpizza/ ./
COPY --from=fe-builder /app/pkg/web/build /app/pkg/web/build
RUN CGO_ENABLED=0 go build -o /bin/quickpizza ./cmd

# Estágio 3: Imagem final enxuta
FROM alpine:3.20
RUN apk --no-cache add ca-certificates curl
COPY --from=builder /bin/quickpizza /bin/quickpizza

EXPOSE 3333 3334 3335

HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -f http://localhost:3333/health || exit 1

ENTRYPOINT ["/bin/quickpizza"]
