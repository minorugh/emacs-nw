# changelog

## TTY 版の配線（起動スクリプト、desktop、.service、switch-emacs.sh）を emacs-nw 側へ集め、dotfiles から外した

### 背景
- TTY 版（emacs-nw）は GUI 版の保険で、GUI 版を壊さないことが最優先
- 起動スクリプト、desktop、.service が dotfiles と .emacs.d の中に混ざり、switch-emacs.sh も dotfiles にあった
- .emacs.d は Emacs の設定、リポジトリ直下は配線（bin、.local、Makefile）と、役割を分けたほうが自然

### 方針
- dotfiles は TTY 版を知らない。GUI 側の変更は、起動スクリプトの pkill（互いを止める排他）と、操作をそろえる割り当て（Keychron の C-]・M-^、C-c b）だけ
- TTY 版が GUI 側のファイルを使うときは、読むか呼ぶだけにする（bin/ の Perl スクリプト、css/、emacs-toggle、emacs-start.sh）。複製しない
- 配線は emacs-nw の bin/ と .local/ に置き、make setup で ~ と /usr/local/bin へ symlink を張る
- restore に残すのは clone だけ（make emacs-nw）。all には含めず、GUI 環境の確認後に単独で実行する
- GUI 版との差分は、diff -rq と、Commentary の [emacs-nw] タグで追えるようにする。ファイル名、ヘッダ、provide は GUI 版のまま変えない
- 各段階の終わりは、GUI も TTY も動く状態にする

### 対応

#### emacs-nw 側
- bin/（emacs-nw-start.sh、term-winctl.sh、emacs-nw-toggle.sh、switch-emacs.sh）と .local/（desktop、.service、アイコン）をリポジトリ直下に置き、旧 .emacs.d/bin/ と css/ を削除
- Makefile の setup に、symlink（~ と /usr/local/bin。sudo）、gnome-terminal の F10・スクロールバー、xfce4 の End・F12・Alt+E をまとめた
- my-restart-emacs（80-hydra-navication.el）を ../bin/ の新パスに、60-markdown.el の css を GUI 側の ~/.emacs.d/css に向けた
- .gitignore に !.emacs.d/README.md を足した（.emacs.d/* を無視しているため）
- inits と elisp の19ファイルの Commentary に、[emacs-nw] タグつきで GUI 版との違いを1行書いた

#### dotfiles 側
- Makefile の emacs-start から term 版の symlink 4か所を、switch-emacs ターゲットごと削除
- emacs-term.desktop、.service、bin/switch-emacs.sh を削除
- README の「term 版 Emacs の F13 と fcitx」の節を削除し、更新履歴に1行足した

#### restore 側
- Makefile に emacs-nw ターゲット（clone のみ、P1 限定）、README に復元の節と、ターゲット一覧の行を足した

#### README
- 直下は短い案内にし、詳細は .emacs.d/README.md（1.5 に差分一覧、9.4 に復元手順）、bin/README.md は別に置いた

### 結果
- emacs-nw の起動、user-emacs-directory、Markdown のプレビュー（css）、my-restart-emacs、darkroom の拡大を確認し、dotfiles の git status が clean のままであることを確認
- make setup は2回目以降も通る（終了コード 0）。Alt+E で GUI 版と TTY 版が切り替わる
- 復元の順序は、restore の make all、dotfiles の baseinstall・make init・emacs-stable・dracula-theme、GUI 環境の確認、make emacs-nw、emacs-nw の make setup、再ログイン

### 再発防止
- dotfiles で make emacs-start や make emacs-toggle を再実行すると、F12 などの割り当てが戻る。そのあと emacs-nw で make setup を流し直す
- make setup は dracula-theme のあとに実行する。dracula-theme が gnome-terminal のプロファイルを初期化するため
- .emacs.d/ の中は、.gitignore に許可の行がないと管理されない。直下のファイルは、足さなくても管理される
- GUI 側のファイルを emacs-nw 側へ移すときは、symlink を先に付け替えてから、元のファイルを消す
- 元にするファイルは、直す前に、最新の版か確かめる（古い版から作ると、あとの直しが戻る）

## make setup に gnome-terminal の曖昧幅を全角にする設定を足し、復元時に手で設定し直さなくて済むようにした

### 背景
- ◎ などの曖昧幅の文字を2セルと数える Emacs に合わせ、端末の「曖昧幅の文字」を「全角」にしている。この設定は gnome-terminal のプロファイル（dconf）にあり、リポジトリに入っていなかった
- dracula-theme は dconf reset -f でプロファイルを初期化するので、復元すると、この設定が半角に戻る
- 00-term.el は、私用領域（Nerd Font のアイコン）の文字幅を2にしている。端末の曖昧幅とセットで効く設定である

### 対応
- Makefile の setup に、cjk-utf8-ambiguous-width を wide にする gsettings の1行を足した（scrollbar-policy と同じ形で、既定プロファイルの UUID は実行時に取る）
- .emacs.d/README.md の 6.3（表と説明）と 9.1 に、曖昧幅の設定を書き、dracula-theme の再実行で消える設定に加えた
- 00-term.el の冒頭のコメントのうち、PLAN.md と dotfiles を指していた2行を、README と emacs-nw の setup に直した

### 結果
- make setup が終了コード 0 で通り、曖昧幅が 'wide' のままであることを確認した

### 再発防止
- 端末の曖昧幅を半角に戻すときは、00-term.el の私用領域の2行と、setup の1行も外す
- gnome-terminal のプロファイルの設定を足すときは、setup に gsettings の行を足す（dracula-theme が初期化するため）

---

最終更新: 2026-12-08
