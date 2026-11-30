# Module maintenance helpers.
#
# deps-latest, deps-others, deps-upgrade, and tidy also run in
# examples/echo and examples/stdlib. Each example is its own module.

.PHONY: help deps-latest deps-others deps-upgrade tidy test vet

GO ?= go
EXAMPLE_DIRS = examples/echo examples/stdlib

help:
	@echo "Targets:"
	@echo "  deps-latest   bump direct caerus-framework/* requires to @latest"
	@echo "  deps-others   bump direct non-caerus requires to @latest"
	@echo "  deps-upgrade  go get -u ./..."
	@echo "  tidy          go mod tidy"
	@echo "  test          go test ./..."
	@echo "  vet           go vet ./..."
	@echo "deps-latest, deps-others, deps-upgrade, and tidy also run in $(EXAMPLE_DIRS)."

DIRECT_MODS = awk ' \
	/^require[ \t]+\(/ { inreq=1; next } \
	/^\)/ { inreq=0; next } \
	/^require[ \t]+[^(	 ]/ { \
		if ($$0 !~ /\/\/[ \t]*indirect/) print $$2; \
		next \
	} \
	inreq { \
		if ($$0 ~ /\/\/[ \t]*indirect/) next; \
		print $$1 \
	} \
	' go.mod

deps-latest:
	@set -eu; \
	for dir in . $(EXAMPLE_DIRS); do \
		echo "==> $$dir"; \
		( \
			cd "$$dir"; \
			mods=$$($(DIRECT_MODS) | grep '^github\.com/caerus-framework/' || true); \
			if [ -z "$$mods" ]; then \
				echo "no caerus-framework module deps"; \
			else \
				args=""; \
				for m in $$mods; do echo "-> $$m@latest"; args="$$args $$m@latest"; done; \
				GOWORK=off $(GO) get $$args; \
				GOWORK=off $(GO) mod tidy; \
				GOWORK=off $(GO) list -m $$mods; \
			fi \
		); \
	done

deps-others:
	@set -eu; \
	for dir in . $(EXAMPLE_DIRS); do \
		echo "==> $$dir"; \
		( \
			cd "$$dir"; \
			mods=$$($(DIRECT_MODS) | grep -v '^github\.com/caerus-framework/' || true); \
			if [ -z "$$mods" ]; then \
				echo "no non-caerus direct deps"; \
			else \
				args=""; \
				for m in $$mods; do echo "-> $$m@latest"; args="$$args $$m@latest"; done; \
				GOWORK=off $(GO) get $$args; \
				GOWORK=off $(GO) mod tidy; \
				GOWORK=off $(GO) list -m $$mods; \
			fi \
		); \
	done

deps-upgrade:
	@set -eu; \
	for dir in . $(EXAMPLE_DIRS); do \
		echo "==> $$dir"; \
		( cd "$$dir" && GOWORK=off $(GO) get -u ./... && GOWORK=off $(GO) mod tidy ); \
	done

tidy:
	@set -eu; \
	for dir in . $(EXAMPLE_DIRS); do \
		echo "==> $$dir"; \
		( cd "$$dir" && $(GO) mod tidy ); \
	done

test:
	$(GO) test ./...

vet:
	$(GO) vet ./...
