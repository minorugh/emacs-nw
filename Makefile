.PHONY: all git clean term-setup

all: git

git: ## Push
	@if [ -n "$$(git status --porcelain)" ]; then \
		echo "##> ✗ 未コミットの変更があります。先に commit してください"; \
		git status --short; \
		exit 1; \
	fi
	@git log --oneline @{u}..HEAD
	git push
	@echo "##> ✓ push 完了"

clean: ## Remove .elc files
	rm -f .emacs.d/inits/*.elc

term-setup: ## gnome-terminal の F10 とスクロールバーを設定する（dracula-theme の後に実行）
	gsettings set org.gnome.Terminal.Legacy.Settings menu-accelerator-enabled false
	gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")/ scrollbar-policy never
	@echo "##> ✓ term-setup 完了"

# ------------------------------------------------------------
# [Read-only] This file opens in read-only mode automatically.
# Toggle editable: C-c C-e  or  qq
# ------------------------------------------------------------
# Local Variables:
# buffer-read-only: t
# End:
