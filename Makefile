SHELL := /bin/bash

.PHONY: help check tree

help:
	@printf '%s\n' \
		'arch-dotfiles targets:' \
		'  make help    Show this help.' \
		'  make check   Run repository-only syntax and consistency checks.' \
		'  make tree    Print the prepared Stow tree.' \
		'' \
		'All targets are read-only. No install, package, Stow, or' \
		'system-modification target exists.'

check:
	@bash -n scripts/backup.sh scripts/restore.sh scripts/lib/backup-common.sh scripts/check-repo.sh
	@test -f stow/zsh/.zshenv
	@test -f stow/zsh/.zshrc
	@test -f stow/mise/.config/mise/config.toml
	@test -f stow/kitty/.config/kitty/kitty.conf
	@test -f stow/starship/.config/starship.toml
	@test -f stow/bottom/.config/bottom/bottom.toml
	@test -f stow/nvim/.config/nvim/init.lua
	@test -f stow/nvim/.config/nvim/lazy-lock.json
	@test -f stow/tmux/.tmux.conf
	@test -f stow/zed/.config/zed/settings.json
	@test -f stow/zed/.config/zed/keymap.json
	@test -f stow/zed/.config/zed/tasks.json
	@test -f stow/glow/.config/glow/glow.yml
	@test ! -e bootstrap.sh
	@test ! -d bootstrap
	@test ! -d tests
	@test ! -e main.sh
	@test ! -d gnome-extensions
	@test ! -e alacritty
	@zsh -n stow/zsh/.zshenv stow/zsh/.zshrc
	@bash scripts/check-repo.sh
	@printf '%s\n' 'repository checks passed'

tree:
	@find stow -maxdepth 4 -print | sort
