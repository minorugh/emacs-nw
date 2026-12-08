# Emacs Configuration for Terminal

## 1. はじめに

* ここは [@minoruGH](https://twitter.com/minorugh) の Emacs 設定のうち、ターミナル版（`emacs -nw`）を解説しているページです。
* 設定の本体は GUI 版と同じ構成で、GUI 版は [GitHub](https://github.com/minorugh/dotfiles/tree/main/.emacs.d) に公開しています。ターミナル版は、GUI 版のファイルをコピーして端末向けに直したものを、別のリポジトリで管理しています。
* GUI 版と共通の部分の解説は、GUI 版の解説ページを参照してください。このページには、ターミナル版に固有の部分と、GUI 版との違いを書いています。

### 1.1. 位置づけ

ターミナル版は、GUI 版の Emacs が使えない場面の保険であると同時に、端末で使う Emacs を体験するための環境です。`~/Dropbox/` 配下の実作業も、GUI 版と同じようにこなせる状態まで仕上げています。

* 日常の環境構築とメンテは、GUI 版の Emacs で行います。ターミナル版は動かすだけです
* GUI 版とターミナル版は同時に起動しません（起動スクリプトが、動いている Emacs を先に止めます）
* ターミナル版は、メイン機（P1）だけで使います

### 1.2. 動作確認環境

以下の環境で使用しています。動作を保証するものではありません。

* ThinkPad P1 Gen1 i7/32GB/1TB
* Debian 13.x x86_64 GNU/Linux（X11 セッション）
* 自分でビルドした GNU Emacs 31.1（GUI 版と同じバイナリ）
* gnome-terminal（専用の app-id で起動）
* fcitx + Mozc（GUI 版）、mozc.el（ターミナル版）
* Keychron K3 Max JIS2 RGB（変換・無変換はマクロで `M-^` / `C-]` を送ります）

### 1.3. ディレクトリ構成

リポジトリの直下は、次のとおりです。

```
~/src/github.com/minorugh/emacs-nw
├── .emacs.d/                     ← Emacs の設定の本体（下の構成）
├── .local/                       ← ~ へ symlink を張るもの（make setup）
│   └── share/
│       ├── applications/emacs-term.desktop
│       ├── dbus-1/services/local.emacsnw.Terminal.service
│       └── icons/hicolor/512x512/apps/emacs-tty.png
├── bin/
│   ├── emacs-nw-start.sh         ← ターミナル版の起動スクリプト
│   ├── term-winctl.sh            ← 端末ウィンドウの前面化・最小化・close
│   ├── emacs-nw-toggle.sh        ← F12 のトグル
│   ├── switch-emacs.sh           ← GUI 版とターミナル版の切り替え（Alt+E）
│   └── README.md                 ← bin/ の説明
├── docs/
│   ├── changelog.md              ← 配線を emacs-nw 側へ移した記録
│   └── tips-emacs-nw.md          ← 理念と経緯の読み物
├── Makefile
└── README.md
```

`.emacs.d/` の中は、次のとおりです。

```
~/src/github.com/minorugh/emacs-nw/.emacs.d
│
├── elisp/                        ← ローカルパッケージ置き場（GUI 版から複製）
│   ├── Makefile
│   ├── commit-msg.el
│   ├── deepl-translate.el
│   ├── dired-permission-help.el
│   ├── evil-cheat-sheet.el
│   ├── evil-leader-tools.el
│   ├── gcal-sync.el
│   ├── markdown-utils.el
│   ├── my-csv-mode.el
│   ├── my-php-mode.el
│   └── post-template.el
├── elpa/
├── inits/
│   ├── 00-term.el                ← ターミナル専用の設定（GUI 版にはない）
│   ├── 01-base.el                ← GUI 版の 00-base.el
│   ├── 02-git.el
│   ├── 03-evil.el
│   ├── 04-ivy.el
│   ├── 05-counsel.el
│   ├── 06-company.el
│   ├── 07-mozc.el
│   ├── 08-functions.el
│   ├── 09-edit.el
│   ├── 10-makefile.el
│   ├── 20-flymake.el
│   ├── 30-selected.el
│   ├── 30-ui.el
│   ├── 30-utils.el
│   ├── 40-dired.el
│   ├── 50-howm.el
│   ├── 60-markdown.el
│   ├── 70-easy-hugo.el
│   ├── 70-neomutt.el
│   ├── 70-neotree.el
│   ├── 70-translate.el
│   ├── 70-yatex.el
│   ├── 80-hydra-browse.el
│   ├── 80-hydra-navication.el
│   ├── 90-darkroom.el
│   ├── 90-xsrv-deploy.el
│   └── 99-calendar.el
├── snippets/
├── tmp/                          ← 各種履歴・キャッシュ
├── early-init.el
├── init.el
└── README.md                     ← この文書
```

GUI 版にあって、ターミナル版にないものは、次のとおりです。

| ファイル | 理由 |
|------|------|
| `01-dashboard.el` | 端末では表示がきれいに出ないので使いません |
| `init-mini.el` | ミニマル起動は GUI 版だけで使います |
| `dashboard-gcal-widget.el`、`dashboard-haiku-widget.el` | dashboard 用なので使いません |
| `bin/` の Perl スクリプト、`css/` | GUI 版のものを読むだけで、複製しません（「7. GUI 版への依存」参照） |

ファイル番号の意味は、GUI 版と同じです。ターミナル版で足したのは、専用の `00-term.el` だけで、これが加わるため、GUI 版の `00-base.el` は `01-base.el` の名前になっています。

### 1.4. GUI 版との関係

設定は GUI 版から独立させています。GUI 版のファイルを手でコピーし、直しているのは次の3種類だけです。GUI 版との差を小さく保つためです。

1. **パス**: `~/.emacs.d` の直書きを `locate-user-emacs-file` に変えています（`--init-directory` で起動するため）
2. **端末に届かないキー**: `:bind` の該当行だけを置き換えています（「3. キー」参照）
3. **evil と mozc の端末向けの調整**: ESC の扱い、カーソル色、候補表示です（「4. Evil Mode」「5. 日本語入力」参照）

方針は3つです。

1. **GUI 版を、ターミナル版に依存させません。** ターミナル版がなくても、GUI 版は同じに動きます。例外は、起動時に互いを止める排他（`pkill`）と、リストア用の `Makefile` に `emacs-nw` ターゲットを足したことだけです
2. **操作は、GUI 版と限りなく同じにします。** Keychron のマクロで `C-]`・`M-^` を送れるので、端末に届かない変換・無変換も、GUI 版と同じ操作に割り当てられます。そのために、GUI 版にも同じ割り当てを入れ、`counsel-switch-buffer` も `C-c b` にそろえました。PC のキーボードだけでは、端末に届かないキーがあり、ターミナル版の機能のすべては使えませんが、承知の上です
3. **ターミナル版の配線は、このリポジトリに持ちます。** 起動スクリプト（`bin/`）、desktop、D-Bus の `.service`、アイコン（`.local/`）は、ここにあり、`make setup` で `~` へ symlink を張ります。dotfiles は、ターミナル版を知りません

GUI 版に手を入れたのは、次の4点だけです。

* Keychron のマクロで、無変換を `C-]`、変換を `M-^` として送ります。GUI 版にも、同じ割り当てを入れています
* `counsel-switch-buffer` を `C-:` から `C-c b` に変え、ターミナル版とそろえました
* GUI 用の `emacs-start.sh` に、起動前に `pkill -x emacs` で、動いている Emacs を止める処理を足しました
* 外部モニターがあれば、そこで最大化して起動するようにしました（`emacs-start.sh` と `emacs-nw-start.sh`）

ターミナル版が、GUI 版側のファイルを使っているものは、3種類あります。`bin/` の Perl スクリプトとバックアップのスクリプト、`css/`、dotfiles の `emacs-toggle`（F12。ターミナル版の端末がないとき）と `emacs-start.sh`（Alt+E）です。どれも、読むか、呼ぶだけで、書き換えません（「7. GUI 版への依存」参照）。

### 1.5. GUI 版との差分一覧

`inits/` と `elisp/` のうち、GUI 版と中身が違うものです。修正したファイルには、Commentary の `;;; Commentary:` の直後に、`[emacs-nw]` のタグつきで、違いを1行書いています。一覧は、次のコマンドで取れます。

```bash
grep -l '\[emacs-nw\]' .emacs.d/inits/*.el .emacs.d/elisp/*.el
diff -rq ~/.emacs.d/inits .emacs.d/inits | grep -v '\.elc'
```

ここに書いた以外の `inits/` と `elisp/` のファイルは、GUI 版と同じです。ファイル名、ヘッダ、`provide` は、GUI 版のまま変えていません。GUI 版だけにあるものは、「1.3」の表のとおりです。

端末専用のファイルは、`00-term.el` だけです（「6. 端末専用の設定」参照）。

| ファイル | GUI 版との違い |
|------|------|
| `01-base.el` | GUI 版の `00-base.el` です。`00-term.el` が加わるため、番号を1つ後ろにしました。中身は、保存先のコメント表記と、空白の違いだけです |
| `03-evil.el` | `[home]` を `toggle-scratch-buffer` に、`evil-want-C-i-jump` を `nil` に（`C-i` と TAB が同じ信号のため）、ESC を `[escape]` にする advice を足しました |
| `05-counsel.el` | `s-a`、`C-,`、`s-s` を、`C-c r`、`C-c m`、`M-s .` に変えました（端末に届かないキーのためです） |
| `06-company.el` | `<muhenkan>` の `company-abort` を外し、yasnippet の保存先を `locate-user-emacs-file` にしました |
| `07-mozc.el` | `s-m`、`s-d`、`s-t` を `C-c j c`、`C-c j w`、`C-c j d` に、候補の表示を overlay に、カーソル色を OSC 12 で端末へ送る形にしました |
| `08-functions.el` | `<f11>`（`toggle-frame-fullscreen`）を外しました（WM が先に受け取るためです） |
| `09-edit.el` | `C-M-@`、`C-/`、`S-<return>` を、`C-c -`、`M-_`、`C-c z` に変えました |
| `30-ui.el` | テーマを `doom-dracula` にし（GUI 版は `doom-one`）、`nyan-mode` を削除しました |
| `30-utils.el` | `which-key-idle-delay` を 0.5 にしました（0.0 だと、ESC で始まる信号のたびに表示が出るためです） |
| `40-dired.el` | `dired-permission-help.el` を `elisp/` からの相対パスで読みます |
| `60-markdown.el` | `howm-fix-code-comments.pl` のパスを、`expand-file-name` と `shell-quote-argument` で組みます |
| `70-easy-hugo.el` | 自分のファイルを開く処理を、`locate-user-emacs-file` にしました |
| `70-neomutt.el` | neomutt から呼ばれたとき、`term-winctl.sh` で端末を前面に出し、編集後に最小化します（「8」参照） |
| `70-translate.el` | コメントのパス表記だけです |
| `70-yatex.el` | コメントの区切り線と、空行だけです |
| `80-hydra-navication.el` | `my-restart-emacs` が `emacs-nw-start.sh` で再起動します。`.`、`i`、`e` が、dotfiles と emacs-nw を指します。終了キーを `<muhenkan>` から `C-g` にしました |
| `elisp/evil-leader-tools.el` | `sen_cleanup.pl` のパスを `expand-file-name` で組みます |
| `elisp/markdown-utils.el` | `gen_toc.pl` のパスを、`expand-file-name` と `shell-quote-argument` で組みます |

## 2. 起動設定

ブートシーケンスは、GUI 版と同じです。

1. `early-init.el` の読み込み
2. `init.el` の読み込み
3. `inits/` のファイル群を読み込み（init-loader 使用）

### 2.1. 起動のしくみ

デスクトップのランチャー（`emacs-term.desktop`）が、リポジトリ直下の `bin/emacs-nw-start.sh` を呼びます。ランチャーとアイコンは、このリポジトリの `.local/` にあり、`make setup` で `~` へ symlink を張ります。

起動スクリプトは、専用の端末（`gnome-terminal --app-id local.emacsnw.Terminal --hide-menubar --maximize`）を開き、その中の `zsh -ic` に、次の3つを順に実行させます。

1. `pkill -x emacs` で、動いている Emacs を止め、`pgrep -x emacs` で終わるまで待つ
2. `GTK_IM_MODULE=none` を渡して、`emacs -nw --init-directory=...` を起動する
3. Emacs が終わったら、`exit` で端末も閉じる

`make setup` は、このスクリプトを `/usr/local/bin` にも symlink します（`switch-emacs.sh` が名前で呼ぶためです）。

| 部分 | 役割 |
|------|------|
| `pkill -x emacs` | GUI 版が動いていれば、先に止めます。同時に動くと、どちらも `server-start` を呼び、履歴や Dropbox 上のファイルを同時に触るためです。名前が emacs の全プロセスを止めるので、別の端末で手で動かしている `emacs -nw` も止まります |
| `xrandr --listmonitors` | 外部モニターがあれば、内蔵画面（横 1920）の右隣、`+1920+0` に最大化して起動します。外部モニターがなければ、位置を指定せず、内蔵画面で起動します。位置は起動オプションで渡します。起動後に動かすと、いったん内蔵画面に出てちらつきます |
| `--app-id local.emacsnw.Terminal` | 専用の端末サーバーで起動します（「2.2. 専用 app-id の端末」参照） |
| `--hide-menubar` | gnome-terminal のメニューバー（ファイル・編集など）を消します。このウィンドウだけに効きます |
| `zsh -ic` | `.zshrc` の環境変数を引き継ぎます。Emacs を `exec` せず、zsh を親に残すので、ウィンドウの ✕ で、gnome-terminal が確認ダイアログを出します。Emacs を終了すれば、`exit` で端末も閉じます |
| `GTK_IM_MODULE=none` | Emacs のプロセスにだけ渡します |
| `--init-directory` | `user-emacs-directory` をこのリポジトリの `.emacs.d` に切り替えます。履歴、elpa、キャッシュは、すべてこちらに作られます |

`my-restart-emacs`（`hydra-dired` の `r`）も、このスクリプトを呼んで、ターミナル版を起動し直します。GUI 版の `my-restart-emacs` は、`emacs-start.sh` を呼びます。

### 2.2. 専用 app-id の端末

gnome-terminal は、入力メソッドの設定を、**サーバーを起動したときの環境変数**で決めます。端末の中の Emacs に `GTK_IM_MODULE=none` を渡しても、端末本体の fcitx には効きません。

mozc 本体のキー設定には F13 があるので、普通の gnome-terminal では、F13 が端末に届く前に fcitx に取られ、Emacs ではなく端末側の mozc が起動します。そこで、`local.emacsnw.Terminal` という専用の app-id の gnome-terminal サーバーを、fcitx を通さない設定（`GTK_IM_MODULE=gtk-im-context-simple`）で起動します。

* 起動の定義は、D-Bus のサービス定義（`local.emacsnw.Terminal.service`）です。このリポジトリの `.local/share/dbus-1/services/` に置き、`make setup` で `~/.local/share/dbus-1/services/` へ symlink を張ります
* `.service` がないと、`--app-id` は「not provided by any .service files」で失敗します
* `--app-id` はサーバーの識別だけで、ウィンドウの `WM_CLASS` は `org.gnome.Terminal` のままです。タスクバーのアイコンは変わりません
* 端末ウィンドウは、名札（`_GTK_APPLICATION_ID = local.emacsnw.Terminal`）で見分けられます。`term-winctl.sh` と `emacs-nw-toggle.sh` が、これを使います（`bin/README.md` 参照）
* サーバーのパス `/usr/libexec/gnome-terminal-server` は、Debian 13 のものです（`.service` の `Exec` に書いています）
* 普段使いの gnome-terminal と GUI 版の Emacs は、変わりません

専用の端末では、F13 が `ESC [ 2 5 ~` という文字の並びで Emacs に届きます。Emacs は、この並びをそのままでは `<f13>` と解釈しないので、`00-term.el` で読み替えます（「3.3. F13 と F14」参照）。

確認は、`gnome-terminal --app-id local.emacsnw.Terminal` で専用の端末を開き、`cat -v` で F13 を押すと `^[[25~` と出ます。普通の gnome-terminal では、F13 で mozc が起動して、何も出ません。

### 2.3. [early-init.el] 早期初期化

GUI 版との違いは、次のとおりです。

* フォント指定（Cica）、`undecorated`、最大化、右モニターへの配置を外しています。フォントとウィンドウの形は、端末が決めます
* `menu-bar-lines` を 0 にします。`tool-bar-lines` と `vertical-scroll-bars` の指定は、端末にはないので外しています
* gnome-terminal のメニューバーとスクロールバーは、Emacs のものではないので、`early-init.el` では消えません。メニューバーは起動スクリプトの `--hide-menubar`、スクロールバーは gsettings で消します（「6.3」参照）
* 高速化の設定（`gc-cons-threshold`、`native-comp-jit-compilation`、`load-prefer-newer` など）と、`tmp/` への `custom-file` は、GUI 版と同じです

### 2.4. [init.el] メイン初期化

GUI 版との違いは、次のとおりです。

* `load-path` と `init-loader-directory` と、終了時の byte-compile の対象を、`locate-user-emacs-file` で指定しています。`~/.emacs.d`（GUI 版）を指さないためです
* `Emacs ready in ... with ... GCs.` のメッセージを、`run-with-timer` で 0.5 秒遅らせています。ターミナル版では、起動フックの直後の処理でエコーエリアから消えてしまうためです

`--init-directory` で指定したパスが存在しないと、Emacs はエラーを出さずに `~/.emacs.d`（GUI 版）に黙ってフォールバックします。起動したら、`C-h v user-emacs-directory` で、このリポジトリを指していることを確認してください。

## 3. キー

端末は、キーを文字の並びとして Emacs に渡すので、Emacs が受け取れないキーや、区別できないキーがあります。GUI 版とキーをそろえる方針は取らず、端末で自然に打てるキーに割り当て直しています。

### 3.1. 端末で届かない・区別できないキー

| キー | Emacs が受け取るもの | 扱い |
|------|------|------|
| `C-/` | `C-_` | 区別できません。undo は `C-_` のままにします |
| `C-:`、`C-,` | `:`、`,` | 届きません |
| `C-@` | `C-SPC` と同じ（set-mark） | `C-SPC` を使わないので、`C-@` を expand-region に割り当てます |
| `C-<tab>`、修飾キー付きの Return | `TAB`、`RET` | 届きません |
| `s-*` | 届きません | 廃止します |
| `F11` | WM（ウィンドウマネージャ）が先に受け取ります | 廃止します |
| `F10` | gnome-terminal のメニューが先に受け取ります | メニューのアクセラレータを無効にして使います（下記） |

割り当てないキーは、次のとおりです。

* `C-[`（= ESC）、`M-[`・`M-O`（`ESC [` と `ESC O` は、矢印キーなどの信号の頭）
* `C-i`（= TAB）、`C-m`（= RET）、`C-j`（= LF）

`F10` を Emacs に届けるために、次のコマンドを実行しています。新しい環境でも必要です。戻すときは、末尾を `true` にします。

```bash
gsettings set org.gnome.Terminal.Legacy.Settings menu-accelerator-enabled false
```

### 3.2. キー対応表（GUI → ターミナル）

直したのは、各ファイルの `:bind` の該当行だけです。

| GUI | ターミナル | ファイル |
|------|------|------|
| `s-c`、`s-v` | 廃止（`M-w`、`C-w`、`C-y` が xclip 経由で効きます） | 01-base |
| `C-<tab>`（quoted-insert） | `C-c q` | 01-base |
| `C-:`（counsel-switch-buffer） | `C-c b`（GUI 版も `C-c b` にしました） | 05-counsel |
| `C-,`（counsel-mark-ring） | `C-c m` | 05-counsel |
| `s-a`（my-counsel-rg-here） | `C-c r` | 05-counsel |
| `s-s`（swiper-thing-at-point） | `M-s .` | 05-counsel |
| `<muhenkan>`（company-abort） | 廃止（標準の `C-g`） | 06-company |
| `s-m`、`s-d`、`s-t`（mozc の設定・単語登録・辞書ツール） | `C-c j c`、`C-c j w`、`C-c j d` | 07-mozc |
| `C-/`（undo-fu-only-redo） | `M-_` | 09-edit |
| `C-@`、`C-M-@`（expand-region） | `C-@`。縮小は、拡大のあとの `-` | 09-edit |
| `S-<return>`（toggle-scratch-buffer） | `C-c z` | 09-edit |
| `[home]`（dashboard-toggle） | `[home]` が toggle-scratch-buffer | 03-evil |
| `<f11>`（toggle-frame-fullscreen） | 廃止 | 08-functions |
| `<f13>`、`<hiragana-katakana>`（my-toggle-input-method） | `<f13>` は 00-term.el で読み替えて GUI 版と同じ。標準の `C-\` でも切り替えられます | 00-term、07-mozc |
| `<f10>`、`<f14>`（my-git-status） | GUI 版と同じ。`<f14>` は 00-term.el で読み替えます | 08-functions、02-git、00-term |
| （GUI 版にはない） | `C-x j`（dired-jump） | 00-term |

### 3.3. F13 と F14

ターミナル版は、GUI 版と同じ F13 で、mozc を起動・切り替えます。Keychron の F13 を F10 に変えると他のアプリにも効くので、キーボード側は変えません。

仕組みは、3つの部品でできています。

1. `emacs-nw-start.sh` が、専用 app-id の gnome-terminal を起動します。F13 は fcitx に取られず、端末まで届きます（「2.2」参照）
2. 端末は、F13 を `ESC [ 2 5 ~` で Emacs に送ります。この並びを、`00-term.el` の `input-decode-map` で `<f13>` に読み替えます。読み替えがないと、`ESC` と `[ 2 5 ~` に分かれて処理され、F1 のヘルプ画面などが開きます
3. 読み替えた `<f13>` を、`07-mozc.el` の `:bind*` で `my-toggle-input-method` に割り当てます

```elisp
(define-key input-decode-map "\e[25~" [f13])
(define-key input-decode-map "\e[26~" [f14])
```

他の F キーも、同じ方法で足せます。F15 以降は、xterm の規則なら F15 = 28、F16 = 29、F17 = 31 です（未確認）。足す前に、`C-h l` で実際の並びを確かめてください。

確認は、F13 を押して、`C-h l`（view-lossage）で見ます。`<f13>` ではなく `ESC [ 2 5 ~` と出たら、読み替えが効いていません。通常の gnome-terminal から Emacs を起動すると、F13 は fcitx に取られて、Emacs に届きません。必ず、`emacs-nw-start.sh`（`emacs-term.desktop`）から起動してください。

### 3.4. Keychron のマクロ

Keychron の変換・無変換は、マクロで、次のキーを送ります。PC のキーボードでは、`<henkan>` と `<muhenkan>` が届きます。

| キー | 送るキー | 役割 |
|------|------|------|
| 無変換 | `C-]` | 万能脱出（`my-quit-dwim`）。hydra を閉じる |
| 変換 | `M-^` | `hydra-dired` を開く。`hydra-dired` の中では `hydra-work` へ |

`C-]` は、evil の state のキーマップで `evil-jump-to-tag` に負けるので、`03-evil.el` の `evil-define-key` で `my-quit-dwim` に割り当てています。GUI 版とターミナル版で、キー名が違う（`<muhenkan>` と `C-]`）ので、各割り当ては2行書いています。`function-key-map` で1本にまとめる方法は、`<muhenkan> is undefined` になるので使えません。

`M-]` と `M-^` に変える案は、ivy のミニバッファの中で `M-]` に割り当てがなく、undefined になるので採りませんでした。`counsel-switch-buffer` を `C-]` にしなかったのも、ivy の中で閉じるキーがなくなるからです。

### 3.5. ウィンドウのショートカット（xfce4）

次のキーは、Emacs の中ではなく、xfce4 のショートカットで割り当てます。`make setup` が設定します。

| キー | 動作 |
|------|------|
| End | `term-winctl.sh close local.emacsnw.Terminal`。前面がターミナル版なら最小化し、普通の端末なら閉じます。GUI 版は、従来どおり、Emacs が最小化に読み替えます |
| F12 | `emacs-nw-toggle.sh`。ターミナル版の端末があれば、最小化と前面化を切り替えます。なければ、dotfiles の `emacs-toggle` に任せます |
| Alt+E | `switch-emacs.sh`。GUI 版とターミナル版を切り替えます |

xfwm4 側の End の割り当ては、`make setup` が外します（なければ何もしません）。dotfiles で `make emacs-toggle` を再実行すると、F12 が元の割り当てに戻るので、そのあと `make setup` を流し直します。Alt+E は、`make setup` が割り当てるため、サブ機には入りません。

## 4. Evil Mode（03-evil.el）

方針と、normal state のキーは、GUI 版と同じです。編集トリガーキー（`i` など）をすべて無効にして、emacs state へは `[escape]` と変換キー（`<f13>`）から入ります。ターミナル版で足した調整は、次の3点です。

### 4.1. ESC の扱い

端末では、ESC は Meta キーの接頭を兼ねます。evil の `evil-esc` は、emacs state では ESC を Meta の接頭として扱うので、そのままでは emacs state から normal state に戻れません。`evil-esc` を advice して、emacs state でも、単独の ESC を `[escape]` として扱います。

```elisp
(defun my-evil-esc-in-emacs-state (orig-fn map)
  "Call ORIG-FN with MAP while `evil-state' is treated as normal."
  (defvar evil-state)
  (let ((evil-state 'normal))
    (funcall orig-fn map)))
(advice-add 'evil-esc :around #'my-evil-esc-in-emacs-state)
```

`M-x` などの Meta キーは、端末が ESC と一緒に送るので、これまでどおり効きます。

### 4.2. C-i と TAB

端末では、TAB と `C-i` が同じ信号です。`evil-want-C-i-jump` を `nil` にして、TAB が jump-forward にならないようにしています。

### 4.3. 万能脱出キー（my-quit-dwim）

動作は、GUI 版の `[muhenkan]` と同じです。`C-]` と `<muhenkan>` の両方に割り当てています（「3.4」参照）。

## 5. 日本語入力（07-mozc.el）

mozc.el は、Emacs の中で完結する入力方式です。端末側の fcitx は、専用の端末で通していません。

### 5.1. 切り替えのキー

| 状況 | キー | 動作 |
|------|------|------|
| normal state | `<f13>`、`<hiragana-katakana>` | emacs state に切り替えて、mozc を ON にします（`my-emacs-state-mozc`）。行末の1文字手前にいるときは、行末に移動してから入ります |
| emacs state | `<f13>`、`<hiragana-katakana>` | mozc を ON/OFF に切り替えます |
| どちらの state でも | `C-\` | 標準の `toggle-input-method` |

`my-toggle-input-method` は、GUI 版とターミナル版で、同じ名前、同じ内容です。normal state の `i` は、`03-evil.el` で無効にしているので、入口は ESC と `<f13>` だけです。依存は、`07-mozc.el` から `03-evil.el` の一方向です。

mozc のツールは、`C-c j c`（設定）、`C-c j w`（単語登録）、`C-c j d`（辞書ツール）で開きます。

### 5.2. 候補の表示

GUI 版は `posframe` で候補を出しますが、端末では使えません。`mozc-candidate-style` を `overlay` にして、テキストの上に重ねて出します。`mozc-cand-overlay-*` の face は、下線・上線・枠を消して、GUI 版と同じ配色にしています。

### 5.3. カーソル色による状態表示

GUI 版は `set-cursor-color` でカーソルの色を変えますが、端末では効きません。代わりに、OSC 12 というエスケープシーケンスを端末に送って、端末のカーソル色を変えます。evil の state と mozc の入力モードによる色は、GUI 版と同じです。

| 状態 | カーソル色 |
|------|------|
| visual state | `#F1FA8C`（黄） |
| normal state | `#50fa7b`（緑） |
| read-only | `#6272A4`（グレー青） |
| direct（emacs state かつ mozc OFF） | `#ffb86c`（オレンジ） |
| hiragana（emacs state かつ mozc ON） | `#B33A3A`（赤） |

* 0.1 秒のアイドルタイマーで更新します。色が変わったときだけ、端末に送ります
* 終了時に、OSC 112 で、端末のカーソル色を元に戻します。`pkill` などで終了して `kill-emacs-hook` が走らないと、色が残ります

## 6. 端末専用の設定（00-term.el）

ターミナル版だけに必要な設定を、このファイルに集めています。

### 6.1. クリップボード（xclip）

端末の Emacs は、そのままでは、X のクリップボードと連携しません。`interprogram-cut-function` と `interprogram-paste-function` を、`xclip` を呼ぶ関数に差し替えています。`M-w`、`C-w`、`C-y` は、これまでどおり使えて、ブラウザなどとやり取りできます。

* コピー（`my-xclip-copy`）: kill-ring に入れた内容を、`xclip -selection clipboard` に送ります
* 貼り付け（`my-xclip-paste`）: `xclip -o` の内容を返します。クリップボードが空のときと、直前の kill と同じときは、何も返しません。`C-y` のたびに同じ内容が kill-ring に積まれるのを防ぐためです

`Ctrl+Shift+V` による貼り付けは、gnome-terminal の機能で、Emacs には貼り付けるテキストとして届きます。KeePassXC のグローバル自動入力は、これと衝突しないよう、`Ctrl+Shift+K` に変えています。

### 6.2. ウィンドウタイトル

端末の Emacs は、そのままではウィンドウのタイトルを設定せず、gnome-terminal の初期タイトル「端末」が残ります。`xterm-set-window-title` を `t` にして、Emacs にタイトルを設定させています。

```elisp
(setq xterm-set-window-title t)
(setq frame-title-format '("%b - GNU Emacs (TTY) at " system-name))
```

タイトルは `frame-title-format` で作ります。`(TTY)` を足して、GUI 版と見分けられるようにしており、`*scratch* - GNU Emacs (TTY) at P1` のように、バッファ名つきで表示されます。この設定は端末の初期化より前に必要なので、`inits/` の最初に読まれる `00-term.el` に置いています。効かないときは、`early-init.el` に移すか、`emacs-nw-start.sh` の `gnome-terminal` に `--title` を付けます。

### 6.3. gnome-terminal 側の設定（gsettings）

gnome-terminal の設定は Emacs の外にあり、`gsettings` で変えます。値は dconf に保存され、リポジトリには入らないので、新しい環境では、次のコマンドで設定します。

```bash
make setup
```

`make setup` は、gnome-terminal の設定のほか、desktop・`.service`・アイコンの symlink も張ります（「2.1」「2.2」参照）。

| 設定 | 目的 |
|------|------|
| `menu-accelerator-enabled false` | F10 を Emacs に届けます（「3.1」参照） |
| `scrollbar-policy never` | プロファイルのスクロールバーを消します |
| `cjk-utf8-ambiguous-width wide` | 「曖昧幅の文字」を全角にします。`00-term.el` の私用領域の設定と対になっています |

曖昧幅は、◎ などの記号の幅です。端末が半角（1セル）で描くと、Emacs が2セルと数える ◎ が、次の文字と重なります。端末を全角にすると、Nerd Font のアイコン（私用領域）も2セルになるので、`00-term.el` で、私用領域の文字幅を2にしています。端末の設定を半角に戻すときは、この2行も外してください。

スクロールバーは、プロファイルの設定です。同じプロファイルを使う他の gnome-terminal にも効きます。プロファイルの UUID は、`dracula.dconf` では固定ですが、`make setup` は `gsettings get org.gnome.Terminal.ProfilesList default` で、実行時に取ります。戻すときは、`gsettings reset` で、同じスキーマとキーを指定します（値は不要です）。

dotfiles の `dracula-theme` は、プロファイルを初期化するので、再実行すると `scrollbar-policy` と曖昧幅の設定も消えます。再実行したあとは、もう一度 `make setup` を実行してください。

メニューバーは、設定ではなく、起動スクリプトの `--hide-menubar` で消しています（「2.1」参照）。`90-darkroom.el` は、darkroom に入るときに、このプロファイルの `font` を一時的に変えます（「8」参照）。

darkroom に入ったままターミナル版の Emacs が止められる（GUI 版の起動による `pkill` など）と、フォントが大きいまま残ります。次にターミナル版を起動すると、基準のフォントに戻ります。すぐ戻すときは、次を実行します。

```bash
gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")/ font 'Monospace 18'
```

### 6.4. その他

* F13・F14 の読み替え（「3.3」参照）
* `C-x j`（`dired-jump`）
* dired へのドロップコピー: Thunar から端末へファイルをドロップすると、gnome-terminal が、シングルクォートで囲んだパスを貼り付けとして送り、Emacs は `xterm-paste` イベントで受け取ります。`dired-mode-map` の `[xterm-paste]` に `my-dired-paste-files` を割り当て、貼られたパスを、現在の dired のディレクトリへコピーします（ファイルは `copy-file`、ディレクトリは中身ごと `copy-directory`）。同名があれば、1つごとに、ポップアップで上書きを確認します。パスは、`my-dired-paste-parse` で、自前で読みます（`#` を含む名前を、`split-string-shell-command` が正しく読めなかったためです）

## 7. GUI 版への依存

ターミナル版の復元は、GUI 版の復元（dotfiles の clone と、`~/.emacs.d` の symlink を張る `make init`）が済んでから行います（「9.4」参照）。

ターミナル版は、次のファイルを、GUI 版側から、読むか、呼ぶだけで使っています。

| ファイル | 使う場所 |
|------|------|
| `gen_toc.pl` | `markdown-utils.el`（`C-c #` など） |
| `howm-fix-code-comments.pl` | `markdown-utils.el`、`60-markdown.el` |
| `sen_cleanup.pl` | `evil-leader-tools.el`（`;c`） |
| `xsrv-backup-smart.sh` | `90-xsrv-deploy.el` |
| `css/`（`markdown-cream.css`、`highlight.min.css`、`highlight.min.js`） | `60-markdown.el`（Markdown のプレビュー） |
| `emacs-toggle`（dotfiles。`/usr/local/bin`） | `emacs-nw-toggle.sh`（F12。ターミナル版の端末がないとき） |
| `emacs-start.sh`（dotfiles。`/usr/local/bin`） | `switch-emacs.sh`（Alt+E） |

2か所に同じファイルを置くと、片方だけ直して食い違うので、実体は GUI 側の1か所にしています。コードに依存先が書いてあり、リポジトリにリンクが残りません。

GUI 側の `~/.emacs.d/bin/` や `css/` を移動したり改名したりすると、ターミナル版が黙って壊れます。そのときは、ターミナル版の参照も見直してください。古い `.elc` が残っていると、書き換え前のパスで動き続けるので、書き換えたら `.elc` を消して、作り直させます。

## 8. UI・外観と、その他の違い

| ファイル | GUI 版との違い |
|------|------|
| `30-ui.el` | テーマを `doom-dracula` にしています（GUI 版は `doom-one`。見分けるためです）。`nyan-mode` は端末で動かないので、削除しています |
| `30-utils.el` | `which-key-idle-delay` を 0.5 にしています（GUI 版は 0.0） |
| `70-neomutt.el` | neomutt から呼ばれたとき、`my-neomutt-setup` で `term-winctl.sh raise` を呼んで端末を前面に出し、`server-done` で `minimize` を呼びます（ターミナル版では `iconify-frame` が効かないためです） |
| `90-darkroom.el` | 文字の拡大は端末では効かないので、`gsettings` で gnome-terminal のフォントを大きくします。基準のフォント（`my-darkroom-term-font-base`）を拡大して設定し、出るとき（と Emacs の起動時・終了時）に基準へ戻します。倍率は 1.2 の `darkroom-text-scale-increase` 乗です（`text-scale-mode-step` の既定値と同じ値を、数値で書いています）。基準は、端末のフォントと同じ値にしてください。同じプロファイルの他の端末も大きくなります |
| `80-hydra-navication.el` | `my-restart-emacs` が、リポジトリ直下の `bin/emacs-nw-start.sh`（`user-emacs-directory` から見て `../bin/`）を呼びます。`hydra-dired` の `.`、`i`、`e` が、ターミナル版のディレクトリを指します |
| `60-markdown.el` ほか | `~/.emacs.d` を `locate-user-emacs-file` に変えています（「7」の GUI 版のスクリプトと `css/` を除く） |

`which-key-idle-delay` が 0.0 だと、端末では、矢印キーや Meta キーが ESC で始まる信号で届くたびに、which-key が ESC のプレフィックスの一覧を出して、行を動かすたびにちらつきます。0.5 秒にすると、`C-x` などの一覧は、0.5 秒後に出ます。

## 9. 運用

### 9.1. commit と push

commit は、GUI 版の Emacs で行います（tig と commit-msg）。push は `make git` です。

| ターゲット | 動作 |
|------|------|
| `make git` | 未コミットの変更があれば止め、なければ push します |
| `make clean` | `.elc` を削除します |
| `make setup` | desktop・`.service`・アイコンの symlink と、`bin/` のスクリプトの `/usr/local/bin` への symlink（sudo）を張り、gnome-terminal の F10・スクロールバー・曖昧幅（全角）、xfce4 の End・F12・Alt+E を設定します（「2.2」「3.5」「6.3」参照。`dracula-theme` の後に実行） |

`.gitignore` は、`.emacs.d/` の中をホワイトリスト方式にしていて、`elpa/`、`eln-cache/`、`tmp/` の中身、`*.elc` は管理しません。`.emacs.d/` の中に新しいディレクトリやファイルを足して管理に加えるときは、`.gitignore` に1行足します。直下のファイル（`README.md`、`Makefile`、`docs/`）は、足さなくても管理されます。

### 9.2. 汚染の確認

ターミナル版から、GUI 版側のファイルを読み書きしていないかを、確認します。

```bash
grep -rn '~/\.emacs\.d' .emacs.d/init.el .emacs.d/early-init.el .emacs.d/inits .emacs.d/elisp | grep -v '\.elc'
```

出力は、「7. GUI 版への依存」の GUI 版のスクリプトと `css/` の参照だけです。それ以外が出たら、`locate-user-emacs-file` に直します。ターミナル版を使ったあとは、GUI 版のリポジトリで `git status` が clean であることも、確認します。

### 9.3. 起動後の確認

* `C-h v user-emacs-directory` が、このリポジトリの `.emacs.d` を指している
* F13 を押して `C-h l` で `<f13>` と出る（`ESC [ 2 5 ~` なら、専用の端末から起動していません）
* `M-w` でコピーした内容が、ブラウザに貼れる
* 終了時の byte-compile が走り、GUI 版のリポジトリが clean のままである
* End、F12、Alt+E が動く（「3.5」参照）

### 9.4. 復元手順

ターミナル版は、GUI 版の復元と動作確認が済んでから、復元します。GUI 版の手順は、dotfiles と arch-debian-restore の README にあります。ここには、ターミナル版の分だけを書きます。

1. restore の `make emacs-nw` で、このリポジトリを `~/src/github.com/minorugh/emacs-nw` に clone します（P1のみ）
2. dotfiles の `dracula-theme` が済んでいることを確認します（このターゲットは、gnome-terminal のプロファイルを初期化します）
3. このリポジトリで `make setup` を実行します（`/usr/local/bin` への symlink に、sudo のパスワードが要ります）
4. 再ログインします（desktop の反映のためです）
5. 起動アイコン（Emacs (Terminal)）から起動し、「9.3. 起動後の確認」を行います。初回は、elpa のインストールで、数分かかります（ネットが必要です）

前提は、次のとおりです。

* GUI 版の復元が済み、`~/.emacs.d/bin/` と `css/` がある（「7. GUI 版への依存」参照）
* `/usr/local/bin/emacs`（dotfiles の `emacs-stable` で作った Emacs 31.1）
* `xclip`、`gnome-terminal`、`xdotool`、`wmctrl`、`xprop`（dotfiles の `PACKAGES`）、`emacs-mozc`（dotfiles の `emacs-mozc`）
* `emacs-start.sh` と `emacs-toggle`（dotfiles の `make emacs-start`、`make emacs-toggle`）が `/usr/local/bin` にある（Alt+E と F12 が呼びます）

手作業が必要なものは、次のとおりです（リポジトリの外にあります）。

* Keychron のマクロ: 無変換を `C-]`、変換を `M-^` として送る設定です（「3.4. Keychron のマクロ」参照）。PC のキーボードだけでは、この2つは使えません
* KeePassXC のグローバル自動入力を `Ctrl+Shift+K` に変える設定です（gnome-terminal の貼り付け `Ctrl+Shift+V` と衝突するためです。「6.1」参照）

Emacs のメジャーバージョンを上げたときは、`emacs-stable` が消すのは GUI 版の `elpa/` と `.elc` だけです。ターミナル版は、次を実行して、作り直させます。

```bash
rm -rf ~/src/github.com/minorugh/emacs-nw/.emacs.d/elpa
rm -f ~/src/github.com/minorugh/emacs-nw/.emacs.d/inits/*.elc ~/src/github.com/minorugh/emacs-nw/.emacs.d/elisp/*.elc
```

## 10. おわりに

ターミナル版は、GUI 版の設定を、そのまま端末に持ち込む形で作りました。キーの割り当てと、端末向けの調整だけを変え、残りは GUI 版と同じ構造です。

* GUI 版と同じ **leaf.el + init-loader** の構成で、ファイルの番号とカテゴリも同じです
* 端末で届かないキーは、各 `:bind` の該当行だけを直し、ターミナル専用のものは `00-term.el` に集めています
* **専用 app-id の gnome-terminal** で、fcitx に F13 を取られず、GUI 版と同じ F13 で mozc を使えます
* **OSC 12** による、端末のカーソル色の切り替えで、evil と mozc の状態を見分けられます
* **xclip** で、X のクリップボードとやり取りします
* 起動スクリプトが、動いている GUI 版を止め、外部モニターがあればそこで起動します
