IMAGE ?= neovim-profile:latest
BUILD_ARGS = --build-arg UID=$(shell id -u) --build-arg GID=$(shell id -g)
DOCKER_RUN = docker run --rm -v $(CURDIR)/nvim:/home/dev/.config/nvim $(IMAGE)

.PHONY: build rebuild run dev update check install

build: ## Build the image for the current user's UID/GID
	docker build $(BUILD_ARGS) -t $(IMAGE) .

rebuild: ## Build without cache (fresh plugins/tools download)
	docker build --no-cache $(BUILD_ARGS) -t $(IMAGE) .

run: ## Open Neovim on the current directory
	./bin/nvim-docker

dev: ## Open Neovim with ./nvim mounted live (no rebuild needed for config edits)
	NVIM_DOCKER_DEV=1 ./bin/nvim-docker

update: ## Update plugins to latest, write nvim/lazy-lock.json, then rebuild
	rm -f nvim/lazy-lock.json
	docker build --target builder $(BUILD_ARGS) -t $(IMAGE)-builder .
	docker run --rm --entrypoint cat $(IMAGE)-builder /home/dev/.config/nvim/lazy-lock.json > nvim/lazy-lock.json
	docker rmi $(IMAGE)-builder
	$(MAKE) build

check: ## Start headless and fail on any startup error
	$(DOCKER_RUN) --headless "+lua require('config.install').check()"

install: ## Symlink nvim-docker into ~/.local/bin
	mkdir -p $(HOME)/.local/bin
	ln -sf $(CURDIR)/bin/nvim-docker $(HOME)/.local/bin/nvim-docker
