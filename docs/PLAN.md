# 2026-11-30

## emacs-nw-start.sh、emacs-term.desktop、.service を emacs-nw 側へ移し、dotfiles から TTY 版の配線を外した

### 背景
- TTY 版（emacs-nw）は GUI 版の保険で、GUI 版を壊さないことが最優先
- 起動スクリプト、desktop、.service が、GUI 版のリポジトリ（dotfiles）と .emacs.d の中に混ざっていた
- .emacs.d は Emacs の設定、リポジトリ直下は配線（起動スクリプト、desktop、service、Makefile）と役割を分けたほうが自然

### 方針
- dotfiles と restore は、TTY のことを知らない。共有は、TTY から GUI 版の bin/ と css/ を読み取るだけ
- GUI 側に残る TTY 絡みの変更は、起動スクリプトの pkill（互いを止める排他）と、操作をそろえる割り当て（Keychron の C-]・C-^、C-c b）だけ
- 復元は、restore の make emacs-nw で clone し、emacs-nw の make setup で配線する
- restore に残すのは clone だけ。clone の前には emacs-nw の Makefile が存在しないため
- 配線の置き場所は、emacs-nw の bin/（起動スクリプト）と .local/（desktop、.service）。~ へは symlink
- README は、.emacs.d/README.md に詳細、直下の README.md はフォルダ構造の案内だけ
- 各フェーズの終わりは、GUI も TTY も動く状態にする

### 対応

#### Step A1: 起動スクリプト、desktop、.service を emacs-nw 側に新設する [x]
- bin/emacs-nw-start.sh（.emacs.d/bin/ から移す。実行権限と冒頭コメントのパスを直す）
- .local/share/applications/emacs-term.desktop（Exec を bin/ の新パスに直す）
- .local/share/dbus-1/services/local.emacsnw.Terminal.service（dotfiles から複製）
- .local/share/icons/hicolor/512x512/apps/emacs-tty.png（~ の実体から複製。desktop の Icon が指す。どのリポジトリにも入っていなかった）
- 旧パスの .emacs.d/bin/emacs-nw-start.sh は、A4 の確認が済むまで消さない（desktop が指しているため）

#### Step A2: Makefile の term-setup を setup に広げる [x]
- desktop、.service、アイコンの symlink（ln -sf）と、gsettings の2項目（F10 とスクロールバー）をまとめる
- アイコンは、~ の実体を symlink で置き換えるので、先に複製を commit してから実行する（実体がただ1つの複製のため）
- 実行順は、dotfiles の dracula-theme が先、setup が後
- 確認済み: make setup のあと、3つの symlink が emacs-nw を指した（desktop の反映は再ログイン後）
- B1 までは、dotfiles の make emacs-start（baseinstall を含む）を実行しない。symlink が dotfiles 側へ戻るため

#### Step A3: パスを新構造に合わせる [x]
- 80-hydra-navication.el の my-restart-emacs が、新しい bin/ を呼ぶ
- 60-markdown.el ほか、css を参照する箇所を、GUI 側の ~/.emacs.d/css に向ける（先に grep で洗い出す）
- .emacs.d/css を削除し、.gitignore の !.emacs.d/css/ を消す（!.emacs.d/bin/ は A4 で消す）
- css の GUI 側との差は markdown.css の1行目のコメントだけで、内容は同じ。参照もないので、GUI 側は直さない
- ~/.emacs.d を残さない確認の grep は、許可する参照（bin の pl・sh、css）だけが出るように直す

#### Step A4: emacs-nw 側の動作確認 [x]
- 再ログインのあと、起動アイコンから TTY 版が起動する
- C-h v user-emacs-directory が emacs-nw を指す
- Markdown のプレビュー（css）と、my-restart-emacs（hydra-dired の r）が動く
- 起動直後に F8 で darkroom のフォントが大きくなる
- dotfiles の git status に、TTY 由来の変更がない（GUI 側で意図して編集中のものは除く）
- 確認済み: 起動アイコンからの起動、user-emacs-directory、Markdown プレビュー（css）、my-restart-emacs、darkroom の拡大
- 確認済み: dotfiles の未コミットの2ファイル（early-init.el、03-evil.el）は、TTY と関係のない GUI 側の別の編集で、コミット済み。TTY 由来の変更はない
- 確認が済んだら、.emacs.d/bin/ を削除し、.gitignore の !.emacs.d/bin/ を消す

#### Step B1: dotfiles から TTY の配線を外す [x]
- dotfiles の Makefile の emacs-start から、次を消す: 説明文の「term 版用 gnome-terminal のサービス定義リンク」の句、emacs-term.desktop の ln、dbus-1/services の mkdir、.service の ln
- xclip は dotfiles の PACKAGES に残す（汎用ツール）。emacs-nw の復元手順に、前提として書く
- dotfiles の emacs-term.desktop と .service を削除する
- dotfiles の README.md にある TTY の記述（emacs-term、emacsnw）を直す
- 順序: A4 の確認が先。逆にすると .service が宙に浮き、TTY が起動しない
- 動作確認に納得してから行う（日数を置いてもよい）
- 済み: Makefile の emacs-start の4か所と、2ファイルの削除（dotfiles の 745aab6、e4c9162。~ の symlink は emacs-nw の実体を指すことを確認済み）
- 済み: dotfiles の README.md の「term 版 Emacs の F13 と fcitx について」の節を削除し、更新履歴に1行足した（0ac0bdc）。確認 grep は0件
- 確認: GUI 版の起動、make emacs-start（空き環境で）が通る

#### Step B2: restore の案内を直す [x]
- Makefile の emacs-nw ターゲット（clone のみ）は残し、echo の案内を make setup に直す
- README_arch-debian-restore.md に、ターミナル版の復元の節を足す（make emacs-nw で clone、emacs-nw で make setup、続きは emacs-nw の README）
- ターゲット一覧の表に emacs-nw の行を足す。all には含めない
- 補足に、emacs-nw はサブ機で clone しないことを足す
- 確認済み: make -n emacs-nw に新しい案内が出る。make help に emacs-nw が載る。all には含まれない

#### Step B3: switch-emacs.sh を emacs-nw/bin へ移す [x]
- emacs-nw: bin/switch-emacs.sh を dotfiles から複製する。setup に、/usr/local/bin への symlink と、Alt+E の割り当て（switch-emacs.sh）を足す。確認: Alt+E で GUI 版と TTY 版が切り替わる
- dotfiles: bin/switch-emacs.sh と Makefile の switch-emacs ターゲットを削除する。emacs-start ターゲットには Alt+E の登録を足さない（サブ機では手動設定）
- 済み: emacs-nw の 5c3cb05、dotfiles の 21a39e0・aa59651。Alt+E で GUI 版と TTY 版が切り替わることを確認済み。dotfiles の README と CHANGELOG に switch-emacs の記述なし（grep 0件）
- 順序: emacs-nw 側の確認が先。dotfiles の README と CHANGELOG の switch-emacs の記述も直す
- 注意: dotfiles の make emacs-start を再実行すると Alt+E が emacs-start.sh に戻る。そのあと emacs-nw で make setup
- README の1.4 の例外は、pkill と restore の emacs-nw ターゲットのままにする

#### Step C1: README を分割する [ ]
- 済み: 詳細を .emacs.d/README.md へ、直下の README.md を短い案内にした。bin/README.md を更新した。別セッションの変更（bin のスクリプト、setup、switch-emacs）を反映した。.gitignore に !.emacs.d/README.md を戻した（ee2bd9a）
- 残り: GUI 版との差分の表と、各ファイルの [emacs-nw] タグ（~/inits-diff.txt のアップロードが要る）。dotfiles の bin/README.md の更新（emacs-nw 側の反映が済んでから）
- .emacs.d/README.md に詳細を置く（いまの直下の README を移す。.gitignore に !.emacs.d/README.md を戻す）
- 1.3 のツリーを、bin/ の移動と css/ の削除に合わせる。1.4 の例外は pkill だけにする
- 6.3 は make setup を使う内容にする。9.1 の .gitignore の説明は、.emacs.d/ の中の話にする
- 9.4 復元手順を新設する（make setup、再ログイン、手作業の項目、メジャーバージョンを上げたとき）
- 直下の README.md は、フォルダ構造と、詳細への案内だけにする
- inits/ と elisp/ の GUI 版との差分を明示する: diff -rq の一覧を、README の表（GUI 版と同じ、端末向けに修正、端末専用）にする
- 修正したファイルの Commentary に、[emacs-nw] のタグつきで、GUI 版との違いを1行書く。ファイル名、ヘッダ、provide は GUI 版のまま変えない
- 別セッションの変更を反映する（handoff-20261201.md）: 差分表（30-ui.el は nyan-mode の有無だけが差、70-neomutt.el は端末向けに修正、00-term.el は dired へのドロップコピーも）、bin/ に term-winctl.sh・emacs-nw-toggle.sh、setup の説明（/usr/local/bin への symlink、End と F12 のショートカット）、1.4 に F12 の emacs-toggle への委譲、9.4 に setup で sudo が要ることと依存（xdotool・wmctrl・xprop）

#### Step C2: 計画書を changelog にする [ ]
- この文書から、作業メモの節、試行錯誤、未完了の印を削る
- 結果と再発防止を書く
- ファイル名を changelog-YYYYMMDD.md（完了日）に改める。完了日が 12-01 なら、すでにある changelog-20261201.md に、この作業の ## を足す（別ファイルにしない）

### 結果
- 完了時に書く

### 再発防止
- 完了時に書く

### 作業メモ（C2 で削除する）

#### 済み
- darkroom の起動直後の F8 エラーを修正済み（倍率を 1.2 の数値に。90-darkroom.el）
- restore の emacs-nw ターゲット（clone のみ、all には含めない）は実装済みで、そのまま残す
- term-setup は実装済み。A2 で setup に広げる
- 直下の README の統一（旧 Step 3）と、4a の README の直しは、C1 で、新しい分割に合わせて使い直す

#### 別セッションで入った変更（changelog-20261201.md、handoff-20261201.md）
- bin/ に term-winctl.sh、emacs-nw-toggle.sh を追加。setup が sudo の symlink と xfce4 のショートカット（End、F12）まで行う。70-neomutt.el、30-ui.el（doom-dracula）、00-term.el（xterm-paste）を変更。emacs-nw-start.sh に ; exit（9eed04f）
- 決定: switch-emacs.sh は emacs-nw/bin へ移す（Step B3）。dotfiles は TTY を知らないまま
- 確認済み: setup の2回目の実行は通った（終了コード0）。ただし出力に、xfwm4 の End を外す行がなかった。Makefile で、外す処理の有無を確認する（新しい機械で End が効くか）
- 注意: dotfiles の make emacs-toggle を再実行すると F12 が元に戻る。そのあと emacs-nw の make setup を流し直す

#### 撤回した案
- inits のファイル名やヘッダを 90-darkroom-term.el のように変えて、GUI 版の複製と区別する案（provide と、参照を書いたコメントの修正が要り、GUI 版との diff も増える）
- desktop と .service を dotfiles に残す案（TTY の知識が dotfiles に残るため）
- restore の Makefile に emacs-nw の復元を寄せる案（clone の前に、emacs-nw の Makefile は存在しないため）
- 直下の README.md に、dotfiles の desktop と .service を特記する案（上の変更で成り立たなくなった）

#### 見送り
- TTY 専用の gnome-terminal プロファイル（効果が小さい。普段使いの端末のフォントが残って困ったとき、見直す）
- GUI のスクリプト4つの複製（共有で許容）
- pkill の方針変更（意図した例外）
- elisp/ の未使用ファイル dashboard-*-widget.el の削除（気になったとき）

#### 未確認
- truecolor の有無（M-: (display-color-cells)）
- ‘ ’ の表示崩れ（曖昧幅文字の扱い）
- GUI 側 02-git.el の冒頭コメント、03-evil.el の lisp-interaction-mode のコメントアウト

#### 再開メモ
- A1〜A4、B1〜B3 は完了。C1 は、差分の表と [emacs-nw] タグが残り（~/inits-diff.txt が要る）。C2 は最後。案 → OK → 実行 → 確認 → 1コミット、の順
- 渡すもの: この計画書、emacs-nw の Makefile、README、dotfiles の Makefile、restore の Makefile
- Makefile は、シンプルに書く。?= は使わず =。防御的なコードは入れない
