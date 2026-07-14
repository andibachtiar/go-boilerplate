# myservice

A Go service exposing the same business logic over multiple protocols — gRPC, REST (HTTP), and WebSocket — with a clean separation between transport and business logic.

## Features

- **Multi-protocol**: gRPC, REST (via [chi](https://github.com/go-chi/chi)), and WebSocket servers run concurrently from a single binary.
- **Shared business logic**: all three transports call into the same `internal/service` layer — no duplicated logic.
- **Graceful shutdown**: all servers listen for `SIGINT`/`SIGTERM` and shut down cleanly via `errgroup` + context cancellation.
- **Clean architecture**: transport (`server/`) → business logic (`service/`) → data access (`repository/`), with `domain/` types shared across layers.

## Project layout

```
myservice/
├── cmd/myservice/          # entrypoint (main.go)
├── internal/
│   ├── config/             # config loading (env/yaml)
│   ├── server/
│   │   ├── grpc/            # gRPC server + handlers
│   │   ├── http/            # REST server (chi) + handlers
│   │   └── ws/               # WebSocket server + handlers
│   ├── service/             # business logic (protocol-agnostic)
│   ├── repository/          # data access (postgres, redis)
│   └── domain/              # core entities/types
├── api/
│   ├── proto/               # .proto definitions
│   └── openapi/             # OpenAPI/Swagger specs
├── gen/                     # generated code (proto, etc.)
├── configs/                 # config.yaml
├── deployments/             # Dockerfile, docker-compose.yaml
├── scripts/                 # build/generate helper scripts
├── Makefile
└── go.mod
```

## Prerequisites

- Go 1.23+
- [golangci-lint](https://golangci-lint.run/) (for `make lint`)
- [buf](https://buf.build/) (for `make proto`, if regenerating gRPC code)
- Docker & Docker Compose (for containerized runs)

## Getting started

Clone the repo and install dependencies:

```bash
go mod tidy
```

Run locally without building a binary:

```bash
make dev
```

Or build and run a binary:

```bash
make build
make run
```

The service will start listening on (defaults, override via env/config):

| Protocol  | Address     |
|-----------|-------------|
| HTTP      | `:8080`     |
| gRPC      | `:50051`    |
| WebSocket | `:8081`     |

## Configuration

Configuration is loaded in `internal/config`. Set values via `configs/config.yaml` or environment variables:

```bash
HTTP_ADDR=:8080
GRPC_ADDR=:50051
WS_ADDR=:8081
DATABASE_URL=postgres://app:app@localhost:5432/myservice?sslmode=disable
REDIS_ADDR=localhost:6379
```

## Running with Docker

Spin up the service alongside Postgres and Redis:

```bash
make docker-up
```

Tear it down:

```bash
make docker-down
```

Build/run the image standalone:

```bash
make docker-build
make docker-run
```

## Development workflow

```bash
make fmt      # format code
make vet      # go vet
make lint     # golangci-lint
make test     # run tests with race detector + coverage
make check    # fmt + vet + lint + test, all together
```

Regenerate protobuf/gRPC code after editing `.proto` files:

```bash
make proto
```

See all available Makefile targets:

```bash
make help
```

## Architecture notes

- **`internal/server/*`** are thin transport adapters — they decode/encode requests and call into `internal/service`, but contain no business logic themselves.
- **`internal/service`** holds business rules and validation, and depends only on `internal/repository` interfaces (not concrete DB implementations), making it easy to test and swap storage backends.
- **`internal/domain`** holds shared entity types used across service, repository, and transport layers.

## License

MIT