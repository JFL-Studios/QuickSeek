.PHONY: run test race lint e2e build docker deploy

run:
	go run ./cmd/server

test:
	go test ./...

# -race needs cgo (gcc). On Windows without gcc, use: make race-docker
race:
	go test -race ./...

race-docker:
	docker run --rm -v "$(CURDIR)":/src -w /src golang:bookworm go test -race ./...

lint:
	gofmt -l .
	go vet ./...

build:
	go build -o bin/server ./cmd/server
	go build -o bin/fakeplayer ./cmd/fakeplayer

# Requires a server running on :8080 (make run).
e2e:
	go run ./cmd/fakeplayer -bots 4 -rounds 2

docker:
	docker build -t quickseek-backend .

deploy:
	flyctl deploy --remote-only --ha=false
