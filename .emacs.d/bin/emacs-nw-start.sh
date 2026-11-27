#!/bin/bash
# emacs-nw-start.sh
# term 版 Emacs を gnome-terminal で起動する。GUI 版が動いていれば先に止める。
# zsh -ic 経由で起動し、.zshrc の環境変数を引き継ぐ（exec-path-from-shell は使わない）。
# 使われている場所: emacs-term.desktop の Exec

pkill -x emacs
exec gnome-terminal --app-id local.emacsnw.Terminal --maximize -- zsh -ic 'exec env GTK_IM_MODULE=none /usr/local/bin/emacs -nw --init-directory="$HOME/src/github.com/minorugh/emacs-nw/.emacs.d" "$@"' zsh "$@"
