ZIG ?= zig
ZIG_FLAGS ?=

.DEFAULT_GOAL := build

.PHONY: all build test fmt fmt-check clean help

all: build

build:
	$(ZIG) build $(ZIG_FLAGS)

test:
	$(ZIG) build test $(ZIG_FLAGS)

fmt:
	$(ZIG) fmt build.zig build.zig.zon src tests

fmt-check:
	$(ZIG) fmt --check build.zig build.zig.zon src tests

clean:
	rm -rf .zig-cache zig-out

help:
	@printf '%s\n' \
		'make build      Build the project' \
		'make test       Run tests' \
		'make fmt        Format source files' \
		'make fmt-check  Check source formatting' \
		'make clean      Remove build artifacts' \
		'make help       Show available targets'
