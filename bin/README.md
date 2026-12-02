# bin/

TTY 版 Emacs（emacs-nw）の配線用スクリプトの置き場。GUI 版の dotfiles/bin とは独立している。

## 一覧

| スクリプト | 役割 | 呼び出し元 | symlink |
|---|---|---|---|
| emacs-nw-start.sh | 専用 app-id の gnome-terminal で TTY 版を起動する。GUI 版は pkill で先に止める | emacs-term.desktop の Exec、my-restart-emacs、switch-emacs.sh | /usr/local/bin（switch-emacs.sh が名前で呼ぶ） |
| term-winctl.sh | app-id 指定で端末ウィンドウを前面化・最小化・close する | 70-neomutt.el、End のショートカット、emacs-nw-toggle.sh | /usr/local/bin |
| emacs-nw-toggle.sh | F12 のトグル。TTY 版の端末があれば最小化と前面化、なければ dotfiles の emacs-toggle に任せる | F12 のショートカット | /usr/local/bin |
| switch-emacs.sh | GUI 版と TTY 版の Emacs を切り替える。TTY 版が動いていれば GUI 版を、GUI 版が動いていれば TTY 版を、どちらも動いていなければ GUI 版を起動する | Alt+E のショートカット | /usr/local/bin |

symlink と、End・F12・Alt+E の割り当ては、リポジトリ直下で `make setup` を実行すると設定される。

## 仕組みの要点

- TTY 版の端末は、名札（`_GTK_APPLICATION_ID = local.emacsnw.Terminal`）で見分ける。`xdotool search --class emacs` には引っかからない
- End は term-winctl.sh close に割り当てる。前面が TTY 版なら最小化、それ以外は通常の close を送る
- GUI 版と TTY 版は同時に起動しない前提。F12 は、TTY 版の端末の有無だけで切り替え先を決める
- switch-emacs.sh は止める処理を持たない。emacs-start.sh と emacs-nw-start.sh が、どちらも先頭で `pkill -x emacs` して終了を待ってから、自分の側を起動する
- switch-emacs.sh は、プロセス名が emacs のものだけを `ps -C emacs -o args=` で見て、引数に `-nw` があれば TTY 版と判定する。emacs-nw-start.sh は端末内に zsh が親として残り、そのコマンドラインにも `emacs -nw` が含まれるため、`pgrep -af` では zsh に当たってしまう
- ✕ の確認ダイアログは、端末の子プロセスに zsh を残す（emacs-nw-start.sh で exec しない）ことで出る

## 使い方

```
term-winctl.sh raise local.emacsnw.Terminal
term-winctl.sh minimize local.emacsnw.Terminal
term-winctl.sh close local.emacsnw.Terminal
```

## 依存

- xdotool、wmctrl、xprop（dotfiles の PACKAGES に含まれる）
- switch-emacs.sh は、dotfiles の emacs-start.sh が /usr/local/bin にあること（dotfiles の `make emacs-start`）
- emacs-nw-toggle.sh は、TTY 版の端末がないとき、dotfiles の emacs-toggle が /usr/local/bin にあること（dotfiles の `make emacs-toggle`）

## 注意

- dotfiles で `make emacs-toggle` を再実行すると、F12 が元の割り当てに戻る。そのあと `make setup` を流し直す
- Alt+E は `make setup` が割り当てる。dotfiles は Alt+E を登録しないので、サブ機（TTY 版を使わない機械）には入らない
