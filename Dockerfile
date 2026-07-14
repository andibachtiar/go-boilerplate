# ---------- build stage ----------
FROM golang:1.23-alpine AS builder

RUN apk add --no-cache git ca-certificates

WORKDIR /src

# leverage layer caching for deps
COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build \
    -ldflags="-s -w" \
    -o /out/myservice \
    ./cmd/myservice

# ---------- runtime stage ----------
FROM alpine:3.20 AS runtime

RUN apk add --no-cache ca-certificates tzdata \
    && addgroup -S app && adduser -S app -G app

WORKDIR /app

COPY --from=builder /out/myservice ./myservice
COPY --from=builder /src/configs ./configs

USER app

# HTTP, gRPC, WS
EXPOSE 8080 50051 8081

ENTRYPOINT ["./myservice"]