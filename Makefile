ZIG ?= zig
ZIG_FLAGS ?=

.DEFAULT_GOAL := build

.PHONY: all build test unit-test integration-test fmt fmt-check clean help

all: build

build:
	$(ZIG) build $(ZIG_FLAGS)

test: unit-test integration-test

unit-test:
	$(ZIG) build test $(ZIG_FLAGS)

integration-test: build
	sh tests/integration.sh

fmt:
	$(ZIG) fmt build.zig build.zig.zon src tests

fmt-check:
	$(ZIG) fmt --check build.zig build.zig.zon src tests

clean:
	rm -rf .zig-cache zig-out

help:
	@echo "Available targets:"
	@echo "  build             Build the project"
	@echo "  test              Run all tests"
	@echo "  unit-test         Run Zig unit tests"
	@echo "  integration-test  Run integration tests"
	@echo "  fmt               Format source files"
	@echo "  fmt-check         Check source formatting"
	@echo "  clean             Remove build artifacts"
	@echo "  help              Display this message"
