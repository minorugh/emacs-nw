# emacs-nw

ターミナル版 Emacs（TTY 版）の設定一式です。GUI 版（dotfiles の `.emacs.d`）が使えない場面の保険として、端末でも、GUI 版と限りなく同じ操作ができることを目指しています。

## フォルダ構造

```
~/src/github.com/minorugh/emacs-nw
├── .emacs.d/                     ← Emacs の設定の本体（詳細は .emacs.d/README.md）
├── .local/                       ← ~ へ symlink を張るもの（make setup）
│   └── share/
│       ├── applications/emacs-term.desktop
│       ├── dbus-1/services/local.emacsnw.Terminal.service
│       └── icons/hicolor/512x512/apps/emacs-tty.png
├── bin/                          ← 起動・ウィンドウ操作のスクリプト（詳細は bin/README.md）
│   ├── emacs-nw-start.sh
│   ├── term-winctl.sh
│   ├── emacs-nw-toggle.sh
│   ├── switch-emacs.sh
│   └── README.md
├── docs/
│   ├── changelog.md              ← 配線を emacs-nw 側へ移した記録
│   └── tips-emacs-nw.md          ← 理念と経緯の読み物
├── Makefile
└── README.md
```

## 詳細

- 設定の詳細、キーの対応、GUI 版との違い、復元手順: `.emacs.d/README.md`
- `bin/` のスクリプトの役割と依存: `bin/README.md`

## 復元

GUI 版の復元と動作確認が済んでから、次の順に実行します。

```bash
cd ~/Dropbox/arch-debian-restore
make emacs-nw
cd ~/src/github.com/minorugh/emacs-nw
make setup
```

続きの手順（再ログイン、手作業の項目）は、`.emacs.d/README.md` の「9.4. 復元手順」を参照してください。

## GUI 版との関係

- dotfiles は、ターミナル版を知りません。desktop、`.service`、アイコン、起動スクリプトは、このリポジトリにあり、`make setup` で `~` へ symlink を張ります
- GUI 版のファイル（`~/.emacs.d/bin/` の Perl スクリプト、`css/`、dotfiles の `emacs-toggle` と `emacs-start.sh`）は、読むか呼ぶだけで、複製しません
- GUI 版に入れた例外は、起動スクリプトの `pkill`（互いに止める排他）と、restore の `Makefile` の `emacs-nw` ターゲット（clone のみ）だけです

## make のターゲット

| ターゲット | 動作 |
|------|------|
| `make setup` | symlink（`~` と `/usr/local/bin`）を張り、gnome-terminal の設定と xfce4 のショートカット（End・F12・Alt+E）を設定します。dotfiles の `dracula-theme` の後に実行します |
| `make git` | 未コミットの変更があれば止め、なければ push します |
| `make clean` | `.elc` を削除します |
