.PHONY: all git clean setup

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

setup: ## desktop・.service・アイコンの symlink を張り、gnome-terminal の F10 とスクロールバーを設定する（dracula-theme の後に実行）
	mkdir -p ${HOME}/.local/share/applications ${HOME}/.local/share/dbus-1/services ${HOME}/.local/share/icons/hicolor/512x512/apps
	ln -vsfn ${PWD}/.local/share/applications/emacs-term.desktop ${HOME}/.local/share/applications/emacs-term.desktop
	ln -vsfn ${PWD}/.local/share/dbus-1/services/local.emacsnw.Terminal.service ${HOME}/.local/share/dbus-1/services/local.emacsnw.Terminal.service
	ln -vsfn ${PWD}/.local/share/icons/hicolor/512x512/apps/emacs-tty.png ${HOME}/.local/share/icons/hicolor/512x512/apps/emacs-tty.png
	gsettings set org.gnome.Terminal.Legacy.Settings menu-accelerator-enabled false
	gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")/ scrollbar-policy never
	@echo "##> ✓ setup 完了。desktop の反映には再ログインが必要です"

# ------------------------------------------------------------
# [Read-only] This file opens in read-only mode automatically.
# Toggle editable: C-c C-e  or  qq
# ------------------------------------------------------------
# Local Variables:
# buffer-read-only: t
# End:
