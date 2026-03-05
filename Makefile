.PHONY: fmt lint check install fmt-lua fmt-sh lint-lua lint-sh install-tools

# Format all files
fmt: fmt-lua fmt-sh

# Lint all files
lint: lint-lua lint-sh

# Format Lua files with StyLua
fmt-lua:
	@stylua .config/wezterm/
	@source ~/.zshrc

# Format shell scripts with shfmt
fmt-sh:
	shfmt -w -i 4 .bin/symlink.sh .config/zsh/*.zsh

# Lint Lua files (check without modifying)
lint-lua:
	stylua --check .config/wezterm/

# Lint shell scripts (check without modifying)
lint-sh:
	shfmt -d -i 4 .bin/symlink.sh .config/zsh/*.zsh

# Check formatting
check: lint

# Install symlinks
install:
	./.bin/symlink.sh

# Install formatting tools
install-tools:
	brew install stylua shfmt
