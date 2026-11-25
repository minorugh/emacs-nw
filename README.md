# emacs-nw

terminal 版 Emacs（`emacs -nw`）専用の設定。GUI 版とは独立している。

- GUI 版: [dotfiles](https://github.com/minorugh/dotfiles/tree/main/.emacs.d)
- 計画と決定ログ: [docs/PLAN.md](docs/PLAN.md)

## 起動

```
emacs -nw --init-directory=~/src/github.com/minorugh/emacs-nw/.emacs.d
```

`--init-directory` で `user-emacs-directory` が切り替わるので、`elpa/`・履歴・キャッシュはすべてこのリポジトリ側に作られる（`.gitignore` で管理対象から外してある）。`~/.emacs.d` には一切触れない。

## 運用

- 設定の編集・commit・push はメイン機の GUI Emacs で行う。terminal 版は動かすだけ
- GUI 版との同時起動はしない
- push は `make git`
