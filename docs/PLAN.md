# emacs-nw 計画書

## 1. 目的と前提

- 目的: プロが愛用する terminal 版の環境を体験して学ぶ。実作業（`~/Dropbox/` 配下）でも使える状態をゴールにする
- 最終形は GUI 版とほぼ同等の構造（`early-init.el`、`init.el`、`inits/` のファイル名と番号も GUI 版と同じ）にする。違いはキーの割り当てと端末向けの調整だけ
- メイン機（P1）のみで使う。サブ機には展開しない（`git pull` もしない）
- 端末は gnome-terminal。日本語入力は Emacs 内の mozc.el
- GUI 版とは同時起動しない
- キーは「端末に寄せる」。届かないキーは、端末で打てるキーに割り当て直す
- 環境構築とメンテはメイン機の GUI Emacs で行う。terminal 版は動かすだけ
- リポジトリは GitHub の private（`minorugh/emacs-nw`）。commit は Emacs（tig / commit-msg）、push は `make git`

## 2. 方針

- 起動: `emacs-term.desktop`（dotfiles 側）の Exec に、絶対パスの `--init-directory=/home/minoru/src/github.com/minorugh/emacs-nw/.emacs.d` を付ける。desktop の変更は再ログインで反映される
- GUI 版（`~/src/github.com/minorugh/dotfiles/.emacs.d`）には手を入れない
- 設定は GUI 版から独立させる。GUI 版のファイルを手でコピーし、直すのは「パス」「届かないキー」「evil への依存」の3種類だけにする（GUI 版との diff を小さく保つ）
- term 版だけに必要なものは `inits/00-term.el` に集める
- elpa は別に持つ。初回起動で自動インストールされる（ネット必要、数分かかる）
- 1ステップごとに動作を確認し、1コミットにする

## 3. 汚染防止

- 設定中に `~/.emacs.d` を残さない。確認は `grep -rn '~/\.emacs\.d' .emacs.d`（0 件）。`'\.emacs\.d'` だと `emacs-nw/.emacs.d` にもヒットする
- `--init-directory` のパスが存在しないと、Emacs はエラーなしで `~/.emacs.d`（GUI 版）に黙ってフォールバックする。起動後は `C-h v user-emacs-directory` で emacs-nw 側を指していることを確認する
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
| `M-_` | `M-_`（`undo-redo` が動く） | 使える |
| `F10` | gnome-terminal のメニューが開く | 端末が横取り |
| `F11` | WM の最大化が実行される | WM が横取り |
| `Ctrl+Shift+V` | gnome-terminal が処理し、Emacs には貼り付けるテキストとして届く | 使える |

- 未確認: `C-,`、`S-TAB`。`M-RET` は要再確認
- `s-*`、変換、無変換、`F13` 以降は、PC のキーボードでは届かない前提
- `‘` `’` の表示が崩れている。曖昧幅文字の扱いを要確認（gnome-terminal の設定と Emacs の幅の扱い）
- truecolor の有無は未確認（`M-: (display-color-cells)`）
- セッションは x11（`XDG_SESSION_TYPE`）。クリップボードは xclip を使う

## 5. キー対応表（GUI → term）

直したのは、各ファイルの `:bind` の該当行だけ。

| GUI | term | ファイル |
|---|---|---|
| `s-c`、`s-v` | 廃止（`M-w`、`C-w`、`C-y` が xclip 経由で効く） | 00-base |
| `C-<tab>`（quoted-insert） | `C-c q` | 00-base |
| `C-:`（counsel-switch-buffer） | `C-c b` | 05-counsel |
| `C-,`（counsel-mark-ring） | `C-c m` | 05-counsel |
| `s-a`（my-counsel-rg-here） | `C-c r` | 05-counsel |
| `s-s`（swiper-thing-at-point） | `M-s .` | 05-counsel |
| `<muhenkan>`（company-abort） | 廃止（標準の `C-g`） | 06-company |
| `<hiragana-katakana>`、`<f13>`（入力切替） | 標準の `C-\` | 07-mozc |
| `s-m`、`s-d`、`s-t`（mozc の設定、単語登録、辞書ツール） | `C-c j c`、`C-c j w`、`C-c j d` | 07-mozc |
| `C-/`、`C-_` | `C-_`（標準の undo）。redo は `M-_` | 00-term |
| （GUI にはない） | `C-x j`（dired-jump） | 00-term |

- 脱出は標準の `C-g`
- `F10`、`F11` は割り当てない

## 6. ステップ

| Step | 内容 | 状態 |
|---|---|---|
| 0 | `init-mini.el` を TTY 用に削った `init.el` | 済 |
| 1 | クリップボード連携（xclip） | 済 |
| 2 | 基本一式を GUI 版と同じ構造で入れる。`early-init.el`、`init.el`、`inits/` の `00-base`、`04-ivy`、`05-counsel`、`06-company`、`07-mozc`、`30-ui`、`30-utils`、`40-dired`、term 専用の `00-term` | 今回 |
| 3 | 残りの GUI の inits を、グループごとに足す（git、functions、edit、evil と hydra 系、howm、markdown など） | 未 |
| 4 | 連番の振り直し | 最後に |

ファイル名と番号は GUI 版のまま。連番は落ち着いてから自分で振り直す。

### Step 2 の確認項目

- 起動後、`C-h v user-emacs-directory` が emacs-nw 側を指している
- 初回起動で elpa のインストールが終わる。2回目以降は、エラーなしで起動する
- doom-dracula、ivy、`M-x`、`C-s`（swiper）、company、dired が動く
- `C-\` で mozc に切り替わり、日本語が入力できる。候補は overlay で出る
- 終了時の byte-compile が走り、dotfiles 側が clean のまま

### Step 2 で TTY での見た目を確認するもの

GUI 版の設定のまま持ち込んだ。崩れたら、そのファイルの該当部分を外す。

- `30-ui.el`: `nerd-icons-dired`（端末のフォントにアイコンが無いと豆腐になる）、`doom-modeline` のアイコン、`nyan-mode`
- `06-company.el`: `company-dot-icons-margin`
- `07-mozc.el`: 候補は `'overlay`（`display-graphic-p` で切り替わる）。カーソル色の leaf は evil が無いので動かない
- `40-dired.el`: `elisp/dired-permission-help.el`、`my-launch-gnome-terminal`、`my-open-tig` などは、まだ term 側に無い（キーを押すとエラーになる）
- `00-base.el`: GUI 版にある `delete-selection-mode` は無い（init-mini にだけあった）

## 7. 未決事項

- evil を入れるか（推奨: Step 3 の後半で判断。`07-mozc.el` の cursor 色の leaf は evil が前提）
- `my-toggle-input-method` は、evil が入るまでキーに割り当てない（`C-\` を使う）

## 8. Phase A: GUI 版の掃除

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

## 9. Makefile

他のリポジトリ（`elisp/` など）と同じ型。コメント付き（`##`）のターゲットは、Emacs の `@` キーのターゲットピッカーに出る。

- `make git`: 未コミットの変更があれば止め、なければ push する（commit は Emacs で済ませておく）
- `make clean`: `.elc` を削除
- ホスト名による分岐はない（サブ機には展開しない）

## 10. 決定ログ

- 2026-11-25: 別リポジトリ + `--init-directory` 方式に決定
- 2026-11-25: GUI 版から独立させる方針に決定
- 2026-11-25: gnome-terminal でキーを実測（上記 4）
- 2026-11-25: 優先順位を決定。GUI 版の掃除と Keychron マクロの撤去が先、term 版は急がない
- 2026-11-25: 環境構築とメンテは GUI Emacs で行う。term 版は動かすだけ
- 2026-11-25: リポジトリ名を `emacs-nw`、GitHub の private に決定
- 2026-11-25: `jk`（`my-revert-buffer`）の削除は意図したものとして確定
- 2026-11-25: `<f13>` を 08-functions.el へ移したのは誤りだったため、07-mozc.el に戻した
- 2026-11-25: Makefile の `git` は `elisp/` の型（未コミット確認つき）に合わせる。ホスト名の分岐は入れない
- 2026-11-25: 起動は `emacs-term.desktop` に絶対パスで `--init-directory` を付けて行う。desktop の反映には再ログインが必要
- 2026-11-25: KeePassXC のグローバル自動入力を `Ctrl+Shift+K` に変更した（gnome-terminal の貼り付け `Ctrl+Shift+V` と衝突していたため）。タスクバーのアイコンは `Icon=emacs` のままにする
- 2026-11-26: 最終形を GUI 版とほぼ同等の構造にする。基本一式（Step 2）を GUI 版と同じ番号のまま一気に入れ、残りはグループ単位で足す。連番の振り直しは最後
- 2026-11-26: 届かないキーは各ファイルの `:bind` の該当行だけ直し、対応表を上記 5 に残す。term 専用のものは `00-term.el` に集める
