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

<!-- 続き: ハマりどころと解決、失敗談、復元手順、AI と進めて分かったこと、おわりに -->
