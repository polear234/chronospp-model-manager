.PHONY: build test vet dist clean

BINARY := chmm
VERSION := 0.2.0
LDFLAGS := -s -w -X main.version=$(VERSION)

build:
	go build -trimpath -ldflags "$(LDFLAGS)" -o $(BINARY) ./cmd/chmm

test:
	go test ./...

vet:
	go vet ./...

dist:
	@mkdir -p dist
	CGO_ENABLED=0 GOOS=linux   GOARCH=amd64 go build -trimpath -ldflags "$(LDFLAGS)" -o dist/chmm-linux-amd64 ./cmd/chmm
	CGO_ENABLED=0 GOOS=linux   GOARCH=arm64 go build -trimpath -ldflags "$(LDFLAGS)" -o dist/chmm-linux-arm64 ./cmd/chmm
	CGO_ENABLED=0 GOOS=darwin  GOARCH=amd64 go build -trimpath -ldflags "$(LDFLAGS)" -o dist/chmm-darwin-amd64 ./cmd/chmm
	CGO_ENABLED=0 GOOS=darwin  GOARCH=arm64 go build -trimpath -ldflags "$(LDFLAGS)" -o dist/chmm-darwin-arm64 ./cmd/chmm
	CGO_ENABLED=0 GOOS=windows GOARCH=amd64 go build -trimpath -ldflags "$(LDFLAGS)" -o dist/chmm-windows-amd64.exe ./cmd/chmm
	CGO_ENABLED=0 GOOS=windows GOARCH=arm64 go build -trimpath -ldflags "$(LDFLAGS)" -o dist/chmm-windows-arm64.exe ./cmd/chmm
	@ls -lh dist/

clean:
	rm -f $(BINARY) $(BINARY).exe
	rm -rf dist/
