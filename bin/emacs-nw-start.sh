#!/bin/bash
# emacs-nw-start.sh
# Updated : 2026-12-01
# term 版 Emacs を gnome-terminal で起動する。GUI 版が動いていれば、起動したターミナル内で先に止める。
# 外部モニターがあれば x=1920 に最大化して起動する。なければ内蔵画面で起動する。
# zsh -ic 経由で起動し、.zshrc の環境変数を引き継ぐ（exec-path-from-shell は使わない）。
# zsh を exec で置き換えず親に残すので、端末の ✕ で確認ダイアログが出る。Emacs が終わると exit で端末も閉じる。
# 使われている場所: emacs-term.desktop の Exec

if xrandr --listmonitors | grep -q '^ 1:'; then
  exec gnome-terminal --app-id local.emacsnw.Terminal --hide-menubar --geometry=+1920+0 --maximize -- zsh -ic 'pkill -x emacs; while pgrep -x emacs > /dev/null; do sleep 0.1; done; env GTK_IM_MODULE=none /usr/local/bin/emacs -nw --init-directory="$HOME/src/github.com/minorugh/emacs-nw/.emacs.d" "$@"; exit' zsh "$@"
else
  exec gnome-terminal --app-id local.emacsnw.Terminal --hide-menubar --maximize -- zsh -ic 'pkill -x emacs; while pgrep -x emacs > /dev/null; do sleep 0.1; done; env GTK_IM_MODULE=none /usr/local/bin/emacs -nw --init-directory="$HOME/src/github.com/minorugh/emacs-nw/.emacs.d" "$@"; exit' zsh "$@"
fi
