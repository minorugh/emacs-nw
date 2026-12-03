# GUI の操作性を保ったまま、端末（TTY）で動く Emacs を作った

メインの Emacs（GUI 版）を汚さず、端末でも限りなく同じ操作で使える Emacs（TTY 版）を作りました。その理念と経緯の記録です。

## はじめに

きっかけは、勉強のために、端末で Emacs を動かしてみようという軽い思いつきでした。最初は、最小限の設定を `emacs -nw` で読ませるだけのものでした。

ところが、GUI 版の設定を少しずつ持ち込み、届かないキーを割り当て直し、日本語入力を通し、ウィンドウの扱いを揃えていくうちに、気づけば GUI 版と遜色ない仕上がりになりました。勉強のためだった TTY 版が、日常の道具として使えるところまで来たことに、自分でも驚いています。

環境は、次のとおりです。

| 項目 | 内容 |
|------|------|
| OS | Debian 13（Xfce4） |
| Emacs | 31.1（自前ビルド） |
| 端末 | gnome-terminal 3.56.2 |
| 日本語入力 | fcitx と mozc（TTY 版は Emacs の中の mozc.el） |
| 機械 | メイン機（P1）とサブ機 |

TTY 版は、メイン機だけで使います。

## 設計の原則

GUI 版は、私の作業の主要なエンジンです。TTY 版を作ることで、GUI 版が壊れるリスクだけは、絶対に避けたいと考えました。そこで、最初に、次の3つの原則を決めました。

### 1. GUI 版を、TTY 版に依存させない

TTY 版がなくても、GUI 版は同じに動きます。GUI 側の設定は、TTY 版のために変更しません。

TTY 版が GUI 版のファイルを使うことはありますが、そのときは、読むか、呼ぶだけです。複製はしません。複製すると、GUI 側を直したときに、片方だけが古くなるためです。

### 2. 操作は、GUI 版と限りなく同じにする

GUI 版で身についた操作を、端末でも、そのまま使えることを目指しました。端末に届かないキーは、別のキーに割り当て直します。ただし、キーボード側のマクロで補える場合は、そちらを使います（詳しくは、後の章で書きます）。

PC のキーボードだけでは、TTY 版の機能のすべては使えません。それは、承知の上です。

### 3. TTY 版の配線は、TTY 版の側に持つ

起動スクリプト、デスクトップのランチャー、D-Bus のサービス定義、アイコンなど、TTY 版を動かすための配線は、TTY 版のリポジトリに置きます。GUI 版のリポジトリ（dotfiles）は、TTY 版の存在を知りません。

### 唯一の例外：互いを止める排他

例外は、起動スクリプトの `pkill -x emacs` です。GUI 版と TTY 版を同時に動かすと、どちらも `server-start` を呼び、履歴や Dropbox 上のファイルを同時に触ってしまいます。そこで、どちらの起動スクリプトも、先頭で、動いている Emacs を止めてから、自分の側を起動します。

## 全体像

### リポジトリの系統図

関係するのは、次の3つのリポジトリです。どれも `~/src/github.com/minorugh/` の下にあります（ほかにも個人のリポジトリがありますが、この記事とは関係がないので、省略します）。

```
~/src/github.com/minorugh
├── dotfiles/               ← GUI 版の Emacs と、OS 側の設定
├── arch-debian-restore/    ← 機械をゼロから復元する入口（実体は Dropbox）
└── emacs-nw/               ← TTY 版の Emacs
```

3つの関係は、次のとおりです。

```
 arch-debian-restore   （復元の入口）
   |
   |-- make all ------------> dotfiles   （GUI 版・OS 側の設定）
   |                             ^
   |                             | 読む・呼ぶだけ
   '-- make emacs-nw -------> emacs-nw   （TTY 版）
                                 |
                                 '-- make setup --> ~ と /usr/local/bin（symlink）
```

- restore が、`make all` で dotfiles を、`make emacs-nw` で emacs-nw を、それぞれ clone します
- emacs-nw は、`make setup` で、自分の配線を `~` と `/usr/local/bin` に symlink します
- emacs-nw が dotfiles を使うときは、読むか、呼ぶだけです。dotfiles は、emacs-nw を知りません

### 3つのリポジトリの役割

| リポジトリ | 役割 |
|------|------|
| dotfiles | GUI 版の設定（`~/.emacs.d` は、ここへの symlink）と、OS 側の設定（symlink、パッケージ）。TTY 版を知らない |
| arch-debian-restore | 機械をゼロから復元する入口。TTY 版については、clone だけを知っている |
| emacs-nw | TTY 版の設定と、配線（起動スクリプト、デスクトップのランチャー、D-Bus の定義、アイコン） |

ここからは、emacs-nw の中身を見ていきます。

### emacs-nw の構成

TTY 版は、`--init-directory` で、`.emacs.d` を指して起動します。GUI 版の `~/.emacs.d` とは、完全に別の場所で動きます。

```
~/src/github.com/minorugh/emacs-nw
├── .emacs.d/                     ← Emacs の設定の本体
├── .local/                       ← ~ へ symlink を張るもの
│   └── share/
│       ├── applications/emacs-term.desktop
│       ├── dbus-1/services/local.emacsnw.Terminal.service
│       └── icons/hicolor/512x512/apps/emacs-tty.png
├── bin/
│   ├── emacs-nw-start.sh         ← 起動スクリプト
│   ├── term-winctl.sh            ← 端末ウィンドウの前面化・最小化・close
│   ├── emacs-nw-toggle.sh        ← F12 のトグル
│   └── switch-emacs.sh           ← GUI 版と TTY 版の切り替え（Alt+E）
├── docs/
├── Makefile
└── README.md
```

リポジトリの直下は配線（`bin/`、`.local/`、`Makefile`）、`.emacs.d/` は Emacs の設定、と役割を分けています。

### 起動の流れ

デスクトップのランチャーから起動すると、次の順に進みます。

1. `emacs-term.desktop` が、`emacs-nw-start.sh` を呼ぶ
2. スクリプトが、専用の端末（`gnome-terminal --app-id local.emacsnw.Terminal`）を開く
3. その中の `zsh -ic` が、動いている Emacs を止めて、終わるまで待つ
4. `emacs -nw --init-directory=...` で、TTY 版を起動する
5. Emacs が終わったら、`exit` で端末も閉じる

### GUI 版との切り替え

GUI 版と TTY 版は、同時には動かさず、次のキーで行き来します。

| キー | 動作 |
|------|------|
| Alt+E | GUI 版と TTY 版を切り替える |
| F12 | 最小化と、前面化のトグル |
| End | 前面が TTY 版なら最小化し、普通の端末なら閉じる |

これらは、Emacs の中のキーではなく、xfce4 のショートカットです。どれも、`make setup` で設定されます。

## ハマりどころと解決

端末で Emacs を使うと、GUI では起きない問題に、次々と当たります。ここでは、主なものを、症状、原因、解決の順に書きます。

### 1. 端末に届かないキーと、Keychron のマクロ

**症状**: GUI 版で使っているキーが、端末では、Emacs に届きません。

**原因**: 端末は、キーを文字の列として Emacs に送ります。そのため、区別できないキーと、届かないキーがあります。実測した主なものは、次のとおりです。

| 押したキー | Emacs が受け取ったもの |
|------|------|
| `C-/` | `C-_`（undo と同じ） |
| `C-:` | `:`（そのまま挿入される） |
| `C-@` | `C-SPC` と同じ |
| `C-<tab>` | `TAB` |
| Return に修飾キーを付けたもの | `RET` |
| `F10` | gnome-terminal のメニューが開く |
| `F11` | WM が最大化を実行する |
| `s-*`、変換、無変換、`F13` 以降 | PC のキーボードでは、届かない |

**解決**: 届かないキーは、端末で打てるキーに割り当て直しました。

| GUI 版 | TTY 版 |
|------|------|
| `s-a`、`C-,`、`s-s` | `C-c r`、`C-c m`、`M-s .` |
| `C-/` | `M-_` |
| `C-M-@`、`S-<return>` | `C-c -`、`C-c z` |
| `s-m`、`s-d`、`s-t` | `C-c j c`、`C-c j w`、`C-c j d` |

`F10` は、gnome-terminal の設定（`menu-accelerator-enabled false`）で、Emacs に届くようにしました。`F11` は、WM が先に受け取るので、割り当てていません。

変換と無変換は、キーボード側で解決しました。Keychron のマクロで、無変換を `C-]`、変換を `C-^` として送ります。万能 ESC（`my-quit-dwim`）と、hydra-dired の入口を、この2つに割り当てています。GUI 版にも、同じ割り当てを入れたので、どちらの Emacs でも、同じ操作になります。

### 2. F13 が fcitx に取られる問題と、専用 app-id

**症状**: TTY 版で F13 を押すと、Emacs ではなく、mozc（fcitx）が起動してしまいます。

**原因**: mozc 本体の設定に、F13 が割り当てられていて、gnome-terminal が fcitx 経由で、それを拾います。gnome-terminal は、入力メソッドを、サーバーを起動したときの環境変数で決めます。

**解決**: TTY 版の専用に、fcitx を通さない gnome-terminal のサーバーを立てました。D-Bus のサービス定義に登録し、起動スクリプトが `--app-id` で指定します。

```
[D-BUS Service]
Name=local.emacsnw.Terminal
Exec=/usr/bin/env GTK_IM_MODULE=gtk-im-context-simple /usr/libexec/gnome-terminal-server --app-id local.emacsnw.Terminal
```

専用の端末では、F13 が `ESC [ 25 ~` という文字の並びで届くので、`input-decode-map` で `<f13>` に読み替えます。確認は、専用の端末で `cat -v` を動かし、F13 を押して、`^[[25~` と出ることです。普通の gnome-terminal では、mozc が起動して、何も出ません。普段使いの端末と GUI 版は、変わりません。

### 3. ESC が Meta の接頭辞になる問題

**症状**: TTY 版で ESC を押しても、`[escape]` として届かず、次のキーを待つ状態になります。

**原因**: TTY では、`evil-esc` が、emacs state の ESC を、Meta の接頭辞として扱います。

**解決**: `evil-esc` を、normal state として評価する advice を足しました。単独の ESC が、`[escape]` として届きます。

```elisp
(defun my-evil-esc-in-emacs-state (orig-fn map)
  (defvar evil-state)
  (let ((evil-state 'normal))
    (funcall orig-fn map)))
(advice-add 'evil-esc :around #'my-evil-esc-in-emacs-state)
```

関連して、`evil-want-C-i-jump` は `nil` にしました。TAB と `C-i` が、同じ信号だからです。また、カーソル移動がもたつく原因は、`which-key-idle-delay` が `0.0` だと、ESC で始まる信号のたびに、表示が出ることでした。TTY 版だけ、`0.5` にしています。

### 4. 端末のフォント拡大

**症状**: darkroom（集中して書くモード）に入っても、文字が大きくなりません。

**原因**: 端末では、文字の大きさを決めるのは、Emacs ではなく、端末です。`text-scale-increase` は、効きません（エラーにもなりません）。gnome-terminal には、アプリ側から、自分のフォントだけを変えるエスケープシーケンスもありません。

**解決**: `gsettings` で、gnome-terminal のプロファイルのフォントを、直接書き換えます。基準のフォント（Monospace 18）を、1.2 の `darkroom-text-scale-increase` 乗倍にして設定し（18 から 26）、出るときと、Emacs の起動・終了時に、基準へ戻します。

**注意**: 同じプロファイルを使う他の端末も、大きくなります。darkroom に入ったまま、Emacs が止められると、フォントが大きいまま残りますが、次に TTY 版を起動すると、基準に戻ります。

### 5. 端末ウィンドウを、名札で見分ける

**症状**: GUI 版の Emacs は、F12 で最小化と復元ができますが、TTY 版には同じ操作がありません。TTY 版の端末は、`xdotool search --class emacs` に、引っかからないため、TTY 版の起動中に F12 を押すと、GUI 版が起動してしまいます。neomutt から TTY 版が呼ばれても、端末が最小化されたままです。TTY 版では、`iconify-frame` も効きません。

**原因**: TTY 版の画面は、Emacs ではなく、gnome-terminal のウィンドウです。

**解決**: 専用の端末だけに付く名札（`_GTK_APPLICATION_ID = local.emacsnw.Terminal`）で、見分けます。通常の端末の名札は、`org.gnome.Terminal` です。`xdotool search --class gnome-terminal` で端末を探し、名札で選びます（`--classname` では、名札が取れません）。操作は、`term-winctl.sh` の1本にまとめました。

```
term-winctl.sh raise local.emacsnw.Terminal
term-winctl.sh minimize local.emacsnw.Terminal
term-winctl.sh close local.emacsnw.Terminal
```

End キーは、xfwm4 全体の「ウィンドウを閉じる」でした。GUI 版は、Emacs が close 要求を最小化に読み替えるので、最小化に見えていましたが、TTY 版は、gnome-terminal が close をそのまま受けて、Emacs ごと終了してしまいます。そこで、End を `term-winctl.sh close` に割り当て、前面が TTY 版なら最小化、それ以外は通常の close を送るようにしました。

### 6. ✕ の確認ダイアログ

**症状**: 端末の ✕ で閉じるときに、確認のダイアログを出したいのですが、出ません。

**原因**: 確認ダイアログは、端末の子プロセスに、zsh が残っているときに出ます。起動スクリプトが、Emacs を `exec` で起動すると、zsh が消えます。

**解決**: 起動スクリプトの内側のコマンドから、`exec` を外し、末尾に `; exit` を付けました。zsh が、親に残るので、✕ で確認が出ます。Emacs を終了すれば、`exit` で、端末も閉じます。

### 7. dired へのドロップコピーと、カーソル色

#### dired へのドロップコピー

GUI 版の dired は、ファイルマネージャからのドラッグ＆ドロップで、コピーできます。TTY 版でも、同じことをしたいと考えました。

端末にファイルをドロップすると、gnome-terminal が、シングルクォートで囲んだパスを、貼り付けとして送ります。Emacs は、これを `xterm-paste` というイベントで受け取ります。`dired-mode-map` の `[xterm-paste]` に、`my-dired-paste-files` を割り当て、貼られたパスを、現在の dired のディレクトリへコピーします。同名のファイルがあれば、1つごとに、ポップアップで上書きを確認します。

パスの読み取りは、自前の関数（`my-dired-paste-parse`）で行います。`split-string-shell-command` は、`#` を含むパスを、正しく読めませんでした。上書きの確認を、エコーエリアの y/n にしないのは、ドロップ直後は、キーボードのフォーカスが、ファイルマネージャに残っていて、端末をクリックするまで、入力を受け付けないためです。

#### カーソル色

GUI 版は、`set-cursor-color` で、入力の状態（Mozc のモード、evil の状態）を、カーソルの色で示します。端末では、Emacs から、カーソルの色を変えられません。そこで、エスケープシーケンス（OSC 12）で、端末にカーソルの色を送ります。色が変わったときだけ送り、Emacs の終了時に、OSC 112 で元に戻します。

```elisp
(send-string-to-terminal (format "\e]12;%s\a" color))
```

<!-- 続き: 失敗談、復元手順、AI と進めて分かったこと、おわりに -->
