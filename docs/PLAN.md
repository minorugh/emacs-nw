# emacs-nw 計画書

## 1. 目的と前提

- 目的: プロが愛用する terminal 版の環境を体験して学ぶ。実作業（`~/Dropbox/` 配下）でも使える状態をゴールにする
- メイン機（P1）のみで使う。サブ機には展開しない（`git pull` もしない）
- 端末は gnome-terminal。日本語入力は Emacs 内の mozc.el
- GUI 版とは同時起動しない
- キーは「端末に寄せる」。GUI のキーは再現しない
- 環境構築とメンテはメイン機の GUI Emacs で行う。terminal 版は動かすだけ
- リポジトリは GitHub の private（`minorugh/emacs-nw`）。commit は Emacs（tig / commit-msg）、push は `make git`

## 2. 方針

- 起動: `emacs -nw --init-directory=~/src/github.com/minorugh/emacs-nw/.emacs.d`
- GUI 版（`~/src/github.com/minorugh/dotfiles/.emacs.d`）には手を入れない
- 設定は GUI 版から独立させる。`init-mini.el` レベルから始め、1ステップ1機能で足す
- GUI 版から手でコピーするときは、`~/.emacs.d` を指す記述をすべて `user-emacs-directory` 基準に直す
- elpa は別に持つ（初回は term 版を一度起動して入れる）
- 1ステップごとに動作を確認し、1コミットにする

## 3. 汚染防止

- 設定中に `~/.emacs.d` の文字列を残さない（0 件にする）
- term 版を使ったあと、dotfiles リポジトリで `git status` が clean であることを確認する
- `.gitignore` はホワイトリスト方式。管理対象が増えるステップで1行ずつ足す

## 4. 実測結果（gnome-terminal）

| 押したキー | Emacs が受け取ったもの | 判定 |
|---|---|---|
| `C-/` | `C-_` | 区別不可（undo と同一） |
| `C-:` | `:`（self-insert） | 届かない |
| `C-@` | `C-@`（= `C-SPC`、set-mark） | 届くが `C-SPC` と同じ |
| `C-<tab>` | `TAB` | 届かない |
| Return に修飾キーを付けた入力 | `RET`（3回の試行とも） | 届かない |
| `Home` `PgUp` `Insert` | `<home>` `<prior>` `<insert>` | 使える |
| `F10` | gnome-terminal のメニューが開く | 端末が横取り |
| `F11` | WM の最大化が実行される | WM が横取り |

- 未確認: `C-,`、`S-TAB`。`M-RET` は要再確認
- `s-*`、変換、無変換、`F13` 以降は、PC のキーボードでは届かない前提
- `‘` `’` の表示が崩れている。曖昧幅文字の扱いを要確認（gnome-terminal の設定と Emacs の幅の扱い）
- truecolor の有無は未確認（`M-: (display-color-cells)`）

## 5. キー方針

- 届かないキーは使わず、標準のキーか `M-` 系、`C-c` 系に割り当て直す
- 脱出は標準の `C-g`。mozc の切替は標準の `C-\`
- undo は標準の `C-_`（`C-x u`）。redo は `M-_`（`undo-redo`）を第一案とする。要動作確認
- `F10` `F11` は割り当てない

## 6. ステップ

| Step | 内容 | 確認項目 |
|---|---|---|
| 0 | `init-mini.el` を TTY 用に削ったもの | 起動、undo/redo、dired、dotfiles が clean |
| 1 | クリップボード連携（xclip） | term 版と GUI のアプリ間でコピー&ペースト |
| 2 | leaf と init-loader の導入、履歴を `tmp/` に集約、`make elpa` | 起動時間、`tmp/` に履歴が出る |
| 3 | mozc | 日本語入力、句読点、候補表示（posframe は使わない） |
| 4 | 補完（fido のままか、ivy 系を入れるか） | 日常操作に不足がない |
| 5 | 実作業系（dired、howm、markdown、git 周り） | `~/Dropbox/` 配下で実作業ができる |
| 6- | 必要に応じて | — |

順序は進めながら調整する。ステップの追加・変更は決定ログに残す。

### Step 0 の内容

`init-mini.el`（GUI 版）から次のように変える。足すのは redo だけ。

- 外す: フォント指定、fullscreen、`scroll-bar-mode`、`tool-bar-mode`、`s-v`、`s-c`、`<henkan>`、`C-_`、`C-/`、`C-:`
- 変える: `savehist-file` を `(locate-user-emacs-file "tmp/savehist")` にする
- 足す: redo を `M-_`（`undo-redo`）に割り当てる
- 残す: `M-/`（kill-current-buffer）、`C-x f`、`C-x j`、`M-w`、`C-w`、wombat テーマ、fido-vertical-mode、electric-pair など

## 7. 持ち込まない候補

dashboard、nyan-mode、doom-modeline のアイコン、neotree、posframe 系、カーソル色による状態表示、変換・無変換・`F13` 以降を使うキー割り当て

## 8. 未決事項

- evil を入れるか（推奨: 初期は入れず、素の Emacs キーで始める。Phase B の後半で判断）
- 起動コマンドの置き場所（dotfiles の zshrc に alias か、リポジトリ内のスクリプトか）
- `my-evil-esc-in-emacs-state` のような ESC まわりの扱い（evil を入れる場合のみ）

## 9. Phase A: GUI 版の掃除

term 版より先に行う。GUI 版の設定から、端末・Keychron 実験の混入分を取り除く。

- [x] Keychron の無変換マクロを撤去（`<muhenkan>` が届くことを確認）
- [x] `gui-cleanup.patch` を適用
  - `C-]` 関連 5 か所（`03-evil.el` 3、`80-hydra-navication.el` 2）
  - `my-evil-esc-in-emacs-state` の advice
  - コメントアウトの残骸 2 か所（`80-hydra-navication.el`）
  - `<f13>` を `07-mozc.el` の `:bind*`（`my-toggle-input-method`）に戻す
- [x] `<f14>` の設定を `02-git.el` に移す
- [ ] `02-git.el` 冒頭コメントの修正（F14 は `02-git.el` 自身。F10 は `08-functions.el`）
- [ ] `03-evil.el` の `lisp-interaction-mode` のコメントアウトを、残すか戻すか決める
- [ ] GUI 再起動後の動作確認と、dotfiles への commit

対象外とした記述: `display-graphic-p` の分岐（`01-dashboard.el`、`05-counsel.el`、`07-mozc.el`、`30-ui.el`）は、2026-11-24 より前からあるため掃除しない。

### GUI 版のキー設計（参考）

- `<f13>`: Keychron で `<hiragana-katakana>` が設定できなかったための代替。PC 単体では `<hiragana-katakana>` を使うので、両方とも `my-toggle-input-method`
- `<f14>`: Keychron の右 Ctrl 単押し。`my-git-status`（`02-git.el`）。PC 単体やサブ機では使えないので、`<f10>` が同じ `my-git-status` の保険
- hydra-work の入口は normal state の `_`
- `jk`（`my-revert-buffer`）は auto-revert があるので意図して削除

## 10. Makefile

他のリポジトリ（`elisp/` など）と同じ型。コメント付き（`##`）のターゲットは、Emacs の `@` キーのターゲットピッカーに出る。

- `make git`: 未コミットの変更があれば止め、なければ push する（commit は Emacs で済ませておく）
- `make clean`: `.elc` を削除
- `make elpa`（Step 2 で追加）: GUI 側から batch で elpa を入れる
- ホスト名による分岐はない（サブ機には展開しない）

## 11. 決定ログ

- 2026-11-25: 別リポジトリ + `--init-directory` 方式に決定
- 2026-11-25: GUI 版から独立させ、`init-mini.el` から1ステップずつ積む方針に決定
- 2026-11-25: gnome-terminal でキーを実測（上記 4）
- 2026-11-25: 優先順位を決定。GUI 版の掃除と Keychron マクロの撤去が先、term 版は急がない
- 2026-11-25: 環境構築とメンテは GUI Emacs で行う。term 版は動かすだけ
- 2026-11-25: リポジトリ名を `emacs-nw`、GitHub の private に決定
- 2026-11-25: `jk`（`my-revert-buffer`）の削除は意図したものとして確定
- 2026-11-25: `<f13>` を 08-functions.el へ移したのは誤りだったため、07-mozc.el に戻した
- 2026-11-25: Makefile の `git` は `elisp/` の型（未コミット確認つき）に合わせる。ホスト名の分岐は入れない
