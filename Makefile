IMAGE ?= neovim-profile:latest
BUILD_ARGS = --build-arg UID=$(shell id -u) --build-arg GID=$(shell id -g)

.PHONY: build rebuild run dev check install

build: ## Build the image for the current user's UID/GID
	docker build $(BUILD_ARGS) -t $(IMAGE) .

rebuild: ## Build without cache
	docker build --no-cache $(BUILD_ARGS) -t $(IMAGE) .

run: ## Open Neovim on the current directory
	./bin/nvim-docker

dev: ## Open Neovim with ./nvim mounted live (no rebuild needed for config edits)
	NVIM_DOCKER_DEV=1 ./bin/nvim-docker

check: ## Start headless with ./nvim and fail on any startup error
	docker run --rm -v $(CURDIR)/nvim:/home/dev/.config/nvim $(IMAGE) --headless \
	  "+lua if vim.v.errmsg ~= '' then io.stderr:write(vim.v.errmsg .. '\n') vim.cmd('cquit 1') end" +qa

install: ## Symlink nvim-docker into ~/.local/bin
	mkdir -p $(HOME)/.local/bin
	ln -sf $(CURDIR)/bin/nvim-docker $(HOME)/.local/bin/nvim-docker
