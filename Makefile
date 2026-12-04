.PHONY: help lint-all validate-all validate build build-all run stop status

help:
	@echo "Targets: lint-all | validate-all | validate ID=<id> | build ID=<id> | build-all | run | stop | status"
	@echo "  make run BUILD=1   — compose up with --build"

lint-all:
	bash scripts/validate-all-images.sh --lint-only

validate-all:
	bash scripts/validate-all-images.sh

validate:
	@test -n "$(ID)" || (echo "make validate ID=<component-id>" && exit 1)
	bash scripts/validate-image.sh "$(ID)"

build:
	@test -n "$(ID)" || (echo "make build ID=<component-id>" && exit 1)
	bash scripts/build-image.sh "$(ID)"

build-all:
	bash scripts/build-all-images.sh

run:
	@extra=; [ -n "$(BUILD)" ] && extra="--build"; \
	bash scripts/run-compose.sh $$extra

stop:
	bash scripts/stop-compose.sh

status:
	bash scripts/status-compose.sh