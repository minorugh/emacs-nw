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

setup: ## desktop・.service・アイコン・term-winctl.sh・emacs-nw-toggle.sh・emacs-nw-start.sh・switch-emacs.sh の symlink を張り、gnome-terminal の F10・スクロールバー・曖昧幅（全角）・End キー・F12・Alt+E を設定する（dracula-theme の後に実行）
	mkdir -p ${HOME}/.local/share/applications ${HOME}/.local/share/dbus-1/services ${HOME}/.local/share/icons/hicolor/512x512/apps
	ln -vsfn ${PWD}/.local/share/applications/emacs-term.desktop ${HOME}/.local/share/applications/emacs-term.desktop
	ln -vsfn ${PWD}/.local/share/dbus-1/services/local.emacsnw.Terminal.service ${HOME}/.local/share/dbus-1/services/local.emacsnw.Terminal.service
	ln -vsfn ${PWD}/.local/share/icons/hicolor/512x512/apps/emacs-tty.png ${HOME}/.local/share/icons/hicolor/512x512/apps/emacs-tty.png
	sudo ln -vsfn ${PWD}/bin/term-winctl.sh /usr/local/bin/term-winctl.sh
	sudo ln -vsfn ${PWD}/bin/emacs-nw-toggle.sh /usr/local/bin/emacs-nw-toggle.sh
	sudo ln -vsfn ${PWD}/bin/emacs-nw-start.sh /usr/local/bin/emacs-nw-start.sh
	sudo ln -vsfn ${PWD}/bin/switch-emacs.sh /usr/local/bin/switch-emacs.sh
	gsettings set org.gnome.Terminal.Legacy.Settings menu-accelerator-enabled false
	gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")/ scrollbar-policy never
	gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")/ cjk-utf8-ambiguous-width wide
	xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/End" -n -t string -s "term-winctl.sh close local.emacsnw.Terminal"
	xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/F12" -n -t string -s "emacs-nw-toggle.sh"
	xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Alt>e" -n -t string -s "switch-emacs.sh"
	@if xfconf-query -c xfce4-keyboard-shortcuts -l | grep -q "^/xfwm4/custom/End$$"; then xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/End" -r; fi
	@echo "##> ✓ setup 完了。desktop の反映には再ログインが必要です"

# ------------------------------------------------------------
# [Read-only] This file opens in read-only mode automatically.
# Toggle editable: C-c C-e  or  qq
# ------------------------------------------------------------
# Local Variables:
# buffer-read-only: t
# End:
