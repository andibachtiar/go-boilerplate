APP_NAME    := service
CMD_DIR     := ./cmd/server
BIN_DIR     := ./bin
PROTO_DIR   := ./api/proto
GEN_DIR     := ./gen

GO          := go
GOFLAGS     :=
LDFLAGS     := -s -w

.PHONY: all build run test lint fmt vet tidy clean docker-build docker-run proto help

all: build

## build: compile the binary into ./bin
build:
	@echo "==> building $(APP_NAME)"
	@mkdir -p $(BIN_DIR)
	$(GO) build $(GOFLAGS) -ldflags="$(LDFLAGS)" -o $(BIN_DIR)/$(APP_NAME) $(CMD_DIR)

## run: build and run the service locally
run: build
	@echo "==> running $(APP_NAME)"
	$(BIN_DIR)/$(APP_NAME)

## dev: run without building a binary (go run)
dev:
	$(GO) run $(CMD_DIR)

## test: run all tests with race detector and coverage
test:
	$(GO) test -race -cover ./...

## test-verbose: run all tests verbosely
test-verbose:
	$(GO) test -race -cover -v ./...

## lint: run golangci-lint
lint:
	golangci-lint run ./...

## fmt: format all Go files
fmt:
	$(GO) fmt ./...
	gofmt -s -w .

## vet: run go vet
vet:
	$(GO) vet ./...

## tidy: tidy and verify go.mod/go.sum
tidy:
	$(GO) mod tidy
	$(GO) mod verify

## proto: regenerate protobuf/grpc code (requires buf or protoc installed)
proto:
	@echo "==> generating proto code"
	buf generate $(PROTO_DIR)

## clean: remove build artifacts
clean:
	rm -rf $(BIN_DIR)
	rm -rf $(GEN_DIR)

## docker-build: build the docker image
docker-build:
	docker build -t $(APP_NAME):latest -f deployments/Dockerfile .

## docker-run: run the docker image
docker-run:
	docker run --rm -p 8080:8080 -p 50051:50051 -p 8081:8081 $(APP_NAME):latest

## docker-up: start via docker-compose
docker-up:
	docker compose -f deployments/docker-compose.yaml up --build

## docker-down: stop docker-compose stack
docker-down:
	docker compose -f deployments/docker-compose.yaml down

## check: run fmt, vet, lint and test together (pre-commit style)
check: fmt vet lint test

## help: show this help message
help:
	@echo "Available targets:"
	@grep -E '^## ' $(MAKEFILE_LIST) | sed 's/## /  /'