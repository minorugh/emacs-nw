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

- 起動: `emacs-term.desktop`（dotfiles 側）の Exec が `bin/emacs-nw-start.sh` を呼ぶ。スクリプトは `pkill -x emacs` で動いている Emacs を止めてから、専用 app-id `local.emacsnw.Terminal` の gnome-terminal（fcitx を通さないサーバー。F13 を fcitx に取られないため。定義は dotfiles の `.local/share/dbus-1/services/`）で `zsh -ic` 経由で起動する（絶対パスの `--init-directory` つき）。別の端末の `emacs -nw` も止まる。desktop の変更は再ログインで反映される
- GUI 版（`~/src/github.com/minorugh/dotfiles/.emacs.d`）には手を入れない。例外が3つある: (1) Keychron のマクロで、無変換を `C-]`、変換を `C-^` として送り、GUI 版にも同じ割り当てを入れた（第5章）。(2) GUI 版の `05-counsel.el` を `C-c b` にそろえた。(3) GUI 用の `emacs-start.sh` にも `pkill -x emacs` を足した
- 設定は GUI 版から独立させる。GUI 版のファイルを手でコピーし、直すのは「パス」「届かないキー」「evil への依存」の3種類だけにする（GUI 版との diff を小さく保つ）
- term 版だけに必要なものは `inits/01-term.el` に集める（`00-term.el` から改名。`01-dashboard` は term で使わないので、01 番を使う。暫定ではなく恒久の置き場所なので、`00-base.el` には統合しない）
- elpa は別に持つ。初回起動で自動インストールされる（ネット必要、数分かかる）
- 1ステップごとに動作を確認し、1コミットにする

## 3. 汚染防止

- 設定中に `~/.emacs.d` を残さない。確認は `grep -rn '~/\.emacs\.d' .emacs.d/init.el .emacs.d/early-init.el .emacs.d/inits .emacs.d/elisp .emacs.d/bin .emacs.d/css`（0 件。`elpa/` は対象外）。`'\.emacs\.d'` だと `emacs-nw/.emacs.d` にもヒットする
- `--init-directory` のパスが存在しないと、Emacs はエラーなしで `~/.emacs.d`（GUI 版）に黙ってフォールバックする。起動後は `C-h v user-emacs-directory` で emacs-nw 側を指していることを確認する
- term 版を使ったあと、dotfiles リポジトリで `git status` が clean であることを確認する
- `.gitignore` はホワイトリスト方式。管理対象が増えるステップで1行ずつ足す

## 4. 実測結果（gnome-terminal）

| 押したキー | Emacs が受け取ったもの | 判定 |
|---|---|---|
| `C-/` | `C-_` | 区別不可（undo と同一） |
| `C-:` | `:`（self-insert） | 届かない |
| `C-@` | `C-@`（= `C-SPC`、set-mark） | `C-SPC` と同じ。`C-@` に割り当てると set-mark を潰す |
| `C-<tab>` | `TAB` | 届かない |
| Return に修飾キーを付けた入力 | `RET`（3回の試行とも） | 届かない |
| `Home` `PgUp` `Insert` | `<home>` `<prior>` `<insert>` | 使える |
| `M-_` | `M-_`（`undo-redo` が動く） | 使える |
| `F10` | 初めは gnome-terminal のメニューが開いた。`menu-accelerator-enabled` を false にしてあり、いまは `my-toggle-mozc` が `F10` で動く | 設定で使える |
| `F11` | WM の最大化が実行される | WM が横取り |
| `Ctrl+Shift+V` | gnome-terminal が処理し、Emacs には貼り付けるテキストとして届く | 使える |

- 未確認: `C-,`、`S-TAB`。`M-RET` は要再確認
- 割り当てないキー: `C-[`（= ESC）、`M-[`・`M-O`（ESC [ と ESC O は矢印キーなどの信号の頭）、`C-i`（= TAB）、`C-m`（= RET）、`C-j`（= LF）
- `M-]` は端末から届くが、ivy の中では束縛がなく undefined になる。閉じるキーには標準の `C-]` を使う
- `F10` を使えるようにしたコマンド: `gsettings set org.gnome.Terminal.Legacy.Settings menu-accelerator-enabled false`（新しい環境でも必要。戻すときは末尾を true）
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
| `C-:`（counsel-switch-buffer） | `C-c b`（GUI 版も `C-c b` にそろえた） | 05-counsel |
| `C-,`（counsel-mark-ring） | `C-c m` | 05-counsel |
| `s-a`（my-counsel-rg-here） | `C-c r` | 05-counsel |
| `s-s`（swiper-thing-at-point） | `M-s .` | 05-counsel |
| `<muhenkan>`（company-abort） | 廃止（標準の `C-g`） | 06-company |
| `<hiragana-katakana>`、`<f13>`（入力切替） | 標準の `C-\`。emacs state のときだけ入/切するのは `F10`（`my-toggle-mozc`） | 07-mozc |
| `s-m`、`s-d`、`s-t`（mozc の設定、単語登録、辞書ツール） | `C-c j c`、`C-c j w`、`C-c j d` | 07-mozc |
| `C-/`（undo-fu-only-redo） | `M-_`。undo は `C-_` のまま | 09-edit |
| `C-@`、`C-M-@`（expand-region） | `C-@`、`C-c -`（`C-SPC` は使わないので、`C-@` を expand-region に割り当てる） | 09-edit |
| `S-<return>`（toggle-scratch-buffer） | `C-c z` | 09-edit |
| `<f10>`（my-git-status） | `C-c g` | 08-functions |
| `<muhenkan>`（my-quit-dwim、hydra の終了） | `C-]`（Keychron のマクロ。`<muhenkan>` の束縛も残す）。GUI 版と同じく normal/emacs の切替つき | 03-evil、80-hydra-navication |
| `<henkan>`（my-hydra-dired） | `C-^`（Keychron のマクロ。`<henkan>` の束縛も残す）。hydra-dired の中では `C-^` と `<henkan>` が hydra-work | 03-evil、80-hydra-navication |
| `<f11>`、`<f13>`、`<f14>` | 廃止（`<f11>` は WM、`<f13>`・`<f14>` は Keychron 用） | 08-functions |
| （GUI にはない） | `C-x j`（dired-jump） | 01-term |

- 脱出は標準の `C-g`。万能 ESC（`my-quit-dwim`）は GUI 版と同じで、`C-]` と `<muhenkan>` に割り当てる（`C-g` 案は不採用）
- evil: TTY では `evil-esc` が emacs state の ESC を Meta prefix にするので、`03-evil.el` に `my-evil-esc-in-emacs-state`（advice）を置いて、単独の ESC を `[escape]` にする。`evil-want-C-i-jump` は nil（TAB と `C-i` が同じ信号のため）
- `my-restart-emacs`（hydra-dired の `r`）は、`emacs-start.sh`（GUI 版を起動する）ではなく、`bin/emacs-nw-start.sh`（gnome-terminal、`pkill -x emacs` つき）で term 版を起動し直す。hydra-dired の `.`、`i`、`e` は emacs-nw 側を指す
- `bin/`、`css/` は GUI 版からコピーし、`~/.emacs.d` を指す記述は `locate-user-emacs-file` に直した（`60-markdown`、`70-easy-hugo`、`markdown-utils`、`evil-leader-tools`）
- `F11` は WM が先に受け取るので、割り当てない
- `F13` は gnome-terminal 経由で fcitx の mozc に取られる（mozc 本体の設定に F13 を追加してあるため）。専用 app-id の端末で抑止済み（第10章 2026-11-28）。専用端末では F13 は `^[[25~` として端末に届くが、Emacs は `<f13>` と解釈しないので、term では使わず、`C-\` と `F10` で切り替える

### term 専用の差分（キー以外を含む、GUI 版のファイルとの違い）

| ファイル | 内容 |
|---|---|
| `01-term.el` | xclip でクリップボード連携（`my-xclip-copy`、`my-xclip-paste`）、`C-x j`（dired-jump） |
| `03-evil.el` | `my-evil-esc-in-emacs-state`（ESC の advice）、`evil-want-C-i-jump` を nil |
| `07-mozc.el` | `F10` を `my-toggle-mozc`、カーソル色の leaf は GUI 専用、候補は overlay |
| `30-ui.el` | `nyan-mode` をコメントアウト、theme を `doom-one`（GUI の `doom-dracula` と区別するため） |
| `30-utils.el` | `which-key-idle-delay` を 0.5（0.0 だと ESC で始まる信号のたびに表示が出てちらつく） |
| `80-hydra-navication.el` | `my-restart-emacs` が `bin/emacs-nw-start.sh`、`.`・`i`・`e` が emacs-nw 側 |
| `60-markdown`、`70-easy-hugo`、`70-translate`、`markdown-utils`、`evil-leader-tools` | `~/.emacs.d` を `locate-user-emacs-file` に |
| `init.el`、`early-init.el` | パスの調整、`Emacs ready` を `run-with-timer` で遅らせる、フォント・ウィンドウ指定を外す |
| `bin/emacs-nw-start.sh` | 専用 app-id の gnome-terminal で起動、`pkill -x emacs` |
| `.local/share/dbus-1/services/local.emacsnw.Terminal.service`（dotfiles 側） | 専用 app-id の gnome-terminal サーバーを、`GTK_IM_MODULE=gtk-im-context-simple`（fcitx を通さない）で起動する定義。`make emacs-start` で symlink |

## 6. ステップ

| Step | 内容 | 状態 |
|---|---|---|
| 0 | `init-mini.el` を TTY 用に削った `init.el` | 済 |
| 1 | クリップボード連携（xclip） | 済 |
| 2 | 基本一式を GUI 版と同じ構造で入れる。`early-init.el`、`init.el`、`inits/` の `00-base`、`04-ivy`、`05-counsel`、`06-company`、`07-mozc`、`30-ui`、`30-utils`、`40-dired`、term 専用の `01-term` | 済 |
| 3 | 残りの GUI の inits を、グループごとに足す | 済（下記。F は保留） |
| 4 | 連番の振り直し | 最後に |

ファイル名と番号は GUI 版のまま（term 専用は `01-term.el`）。連番は落ち着いてから自分で振り直す。

### Step 3 のグループ

| 順 | グループ | 内容 | 状態 |
|---|---|---|---|
| A | `08-functions`、`09-edit` | `my-launch-gnome-terminal`、F キー、`electric-pair-mode`、undo-fu、expand-region、scratch の保存 | 済 |
| B | `50-howm`、`60-markdown`、`99-calendar` | 実作業に直結 | 済 |
| C | `02-git`、`10-makefile`、`20-flymake`、`30-selected` | dired の `t`、`[`、`]`、`b`、`p` が動くようになる | 済 |
| D | `03-evil`、`80-hydra-navication`、`80-hydra-browse` | evil と hydra。独自のキー設計が詰まっているので前倒し | 済 |
| E | `70-*`、`90-darkroom` | easy-hugo、neomutt、neotree、translate、yatex | 済 |
| F | `01-dashboard`、`90-xsrv-deploy` | `01-dashboard` は term では使わない。`90-xsrv-deploy` は導入済みで動くが、term から deploy する予定はなく、246 行目に `~/.emacs.d` の参照が残る。term から外す案を確認中 | 保留 |

`elisp/` のファイルは GUI 版からコピーする。`my-php-mode.el`、`my-csv-mode.el`（09-edit の `:mode`）、`dired-permission-help.el`（40-dired）が最初の対象。コピーしたら `~/.emacs.d` の文字列がないことを確認する。

### Step 2 の確認項目

- 起動後、`C-h v user-emacs-directory` が emacs-nw 側を指している
- 初回起動で elpa のインストールが終わる。2回目以降は、エラーなしで起動する
- doom-one（GUI の doom-dracula と区別するため）、ivy、`M-x`、`C-s`（swiper）、company、dired が動く
- `C-\` で mozc に切り替わり、日本語が入力できる。候補は overlay で出る
- 終了時の byte-compile が走り、dotfiles 側が clean のまま

### Step 2 で TTY での見た目を確認するもの

GUI 版の設定のまま持ち込んだ。崩れたら、そのファイルの該当部分を外す。

- `30-ui.el`: `nerd-icons-dired`（端末のフォントにアイコンが無いと豆腐になる）、`doom-modeline` のアイコン。`nyan-mode` は動かなかったのでコメントアウトした
- `06-company.el`: `company-dot-icons-margin`
- `07-mozc.el`: 候補は `'overlay`（`display-graphic-p` で切り替わる）。入力状態はモードラインの「あ」で見る。カーソル色の leaf は GUI 専用（`:if (display-graphic-p)`）
- `40-dired.el`: `my-launch-gnome-terminal`、`my-open-tig` などは、Step 3 で term 側に入った。`dired-permission-help.el` も `elisp/` に複製済み
- `00-base.el`: GUI 版にある `delete-selection-mode` は無い（init-mini にだけあった）

## 7. 未決事項と宿題

- **`[home]`:** `03-evil.el` の `[home] . dashboard-toggle` が、term では関数がなくエラーになる。term 版だけ削除する案
- **`90-xsrv-deploy`:** 246 行目の `~/.emacs.d/bin/xsrv-backup-smart.sh` は、GUI 側のスクリプトを実行している（term の `bin/` には無い）。term から deploy する予定はないので、term から外す案を確認中
- **`doom-one`:** `30-ui.el` に doom-dracula 向けの色の上書きがあれば、見え方を確認する
- `my-toggle-input-method` は、term では `my-toggle-mozc`（`F10`）に置き換えた（解決済み）
- F13 の抑止は、専用 app-id の gnome-terminal（fcitx を通さない）で解決した（解決済み）

## 8. Phase A: GUI 版の掃除

term 版より先に行う。GUI 版の設定から、端末・Keychron 実験の混入分を取り除く。

- [x] Keychron の無変換マクロを撤去（`<muhenkan>` が届くことを確認）。のちに、term 用として `C-]`・`C-^` を送るマクロを設定し直した（第2章の例外）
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
- 2026-11-26: Step 2 を導入。`nyan-mode` は動かなかったので `30-ui.el` でコメントアウト
- 2026-11-26: F13 が端末側の mozc を起動するのは、mozc 本体の設定に F13 を追加してあり、gnome-terminal が fcitx 経由でそれを拾うため。term では `C-\` に統一し、現状のままにする
- 2026-11-26: term ではカーソル色による状態表示はしない（入力状態はモードラインの「あ」）。03-evil を入れるときに `*my-mozc-cursor` を GUI 専用にする
- 2026-11-26: Step 3 をグループ A〜E に分ける。`C-@` は `C-SPC` と同じ信号なので、expand-region は `C-c =`、`C-c -` に移す
- 2026-11-26: 【evil は入れる】`03-evil` と `80-hydra-navication` に独自のキー設計が詰まっているため、グループ D を前倒しする。`*my-mozc-cursor` は GUI 専用（`:if (display-graphic-p)`）にした。万能 ESC と hydra-dired の入口は、のちに Keychron のマクロの `C-]`・`C-^` に決まった
- 2026-11-26: `C-c =` は押しにくいので、expand-region を `M-@` に変更したが、うまく動かなかった
- 2026-11-26: `my-restart-emacs` が GUI 版に戻ってしまうので、term 版では再起動を直す（`gtk-launch` 案は採らず、`bin/emacs-nw-start.sh` 方式になった）
- 2026-11-26: （不採用）万能 ESC（`my-quit-dwim`）を `C-g` に割り当てる案。normal/emacs の切替は ESC がやるので外し、最後は `keyboard-quit` にする。mozc-mode-map の上書きと evil の motion state の上書きは不要（evil は素の `C-g` を割り当てておらず、mozc は割り当てのないキーを既定の割り当てに戻す）。mark の代わりは normal state の `@`（`evil-visual-char`）
- 2026-11-26: `C-SPC` は使っていないので、expand-region は `C-@` にする（`C-@` と `C-SPC` は TTY で同じ信号）。縮小の単独キーは `C-c -` のまま。evil の normal state では `@` が `evil-visual-char` なので、繰り返しの `@` は evil 導入後に再確認する
- 2026-11-27: 万能 ESC は `C-]`（Keychron のマクロ）と `<muhenkan>` に、変換は `C-^`（同）と `<henkan>` に決定。GUI 版にも同じ割り当てを入れた。「GUI を汚さない」原則の、意図した例外
- 2026-11-27: inits の残りを一括導入した（`01-dashboard` と `90-xsrv-deploy` を除く）。dired の `.`、`i`、`e` は emacs-nw 側を指す
- 2026-11-27: `bin/`、`css/` を GUI 版からコピーし、`~/.emacs.d` を指す記述を `locate-user-emacs-file` に直した。`.gitignore` に `bin/`、`css/` を追加
- 2026-11-27: Meta 系（`M-]`、`M-^`）を Keychron のマクロにする案は、ivy の中で `M-]` が undefined になるので中止し、`C-]`・`C-^` のままにした（GUI と term の両方）。`counsel-switch-buffer` は `C-c b`（GUI もそろえた）
- 2026-11-27: カーソル移動のもたつきの原因は、`which-key-idle-delay` が 0.0 だと ESC で始まる信号のたびに表示が出ること。term だけ 0.5 にした
- 2026-11-27: dashboard は term では使わない（`01-dashboard` は導入しない）
- 2026-11-27: 端末を xfce4-terminal に替えたが、動きが違ったので gnome-terminal に戻した。`emacs-nw-start.sh` の `pkill -x emacs`（起動前の入れ替え）は残す。GUI 用の `emacs-start.sh` にも足した（例外）
- 2026-11-27: term 版の `F10` を `my-toggle-mozc`（emacs state のときだけ mozc を入/切）にした。`F13` の抑止は宿題
- 2026-11-27: term 版の theme を `doom-one` にした（GUI の `doom-dracula` と区別するため）
- 2026-11-27: `00-term.el` は暫定ではなく、term 専用の置き場所なので、`00-base.el` に統合せず、`01-term.el` に改名して残す
- 2026-11-27: `90-xsrv-deploy` を導入した（動作は問題なし）。term から deploy する予定はなく、246 行目に `~/.emacs.d` の参照が残るので、term から外す案を確認中
- 2026-11-28: F13 が端末側の mozc を起動する問題は、emacs-nw 専用の app-id `local.emacsnw.Terminal` の gnome-terminal サーバーを、fcitx を通さない `GTK_IM_MODULE=gtk-im-context-simple` で起動して防いだ（D-Bus のサービス定義を dotfiles の `.local/share/dbus-1/services/` に置き、`make emacs-start` で symlink。`emacs-nw-start.sh` が `--app-id` で指定）。mozc 本体の設定から F13 を外す案は、GUI の Keychron に影響するので採らなかった
- 2026-11-28: 専用端末では F13 が `^[[25~` として届くが、Emacs は `<f13>` と解釈しないので、`07-mozc.el` に F13 の割り当ては入れない（`C-\` と `F10` のまま）
