# emacs-nw 復元・整理 作業計画書

作成: 2026-11-30（同日更新: Step 1・2 完了、restore の方針を `emacs-nw` ターゲットに変更）

## 1. 目的

- emacs-nw（TTY 版 Emacs）を、`git clone` と少ない手順で復元できるようにする
- GUI 版（主要エンジン）を、TTY 版のために壊さない・変更しない
- 復元に必要な手順を、README に残す

## 2. 理念（決定済み）

- GUI 側は TTY のために変更しない。例外は次の2つだけ
  - 起動スクリプトの排他（`emacs-start.sh` と `emacs-nw-start.sh` の `pkill -x emacs`）
  - restore への `emacs-nw` ターゲットの追加（clone のみ。既存の `github` と `all` は変えない）
- TTY から GUI のスクリプト4つ（`gen_toc.pl`、`howm-fix-code-comments.pl`、`sen_cleanup.pl`、`xsrv-backup-smart.sh`）を実行するのは許容する。GUI 側を書き換えないため。複製はしない
- キー操作を GUI と TTY でそろえる工夫（Keychron の `C-]`・`C-^`、`C-c b`）は、共有の問題とは別の課題。そのまま残す
- `emacs-term.desktop` と `.service` の symlink は、dotfiles の `emacs-start` に残す。すでに動いており、移すと GUI のリポジトリを触る機会が増えるため
- TTY 専用の gnome-terminal プロファイルは作らない（下記「5. 見送り」）

## 3. 確認できた事実

- dotfiles の `emacs-start`: `emacs-start.sh`、`emacs-term.desktop`、`emacs.desktop`、`emacsclient.desktop`、`local.emacsnw.Terminal.service` を symlink 済み
- restore の `github`: P1 限定。emacs-nw は含めない。別の `emacs-nw` ターゲットを新設済みで、`all` には入れず、GUI 環境の復元と確認が済んでから、単独で実行する
- emacs-nw は symlink を使わず、`emacs-term.desktop` の Exec から絶対パスで直接実行。git 管理され、GitHub の private に push 済み
- gnome-terminal は 3.56.2。`--profile` と `--zoom` はあるが、今回は使わない
- `dracula.dconf` のプロファイルは1つ。UUID は固定（`b1dcc9dd-...`）、`font='Monospace 18'`
- 現在のプロファイルに、手で設定した `scrollbar-policy='never'` が入っている。リポジトリの `dracula.dconf` には入っていない。`dracula-theme`（`dconf reset -f`）を再実行すると消える
- 依存パッケージは、dotfiles の `PACKAGES`（xclip、gnome-terminal）と `emacs-mozc` が担当。`zsh` と `xrandr` は、OS 標準を前提にしている
- リポジトリ直下に古い `README.md`（26082 バイト）がある。最新は `.emacs.d/README.md`

## 4. 作業ステップ

進め方: 1ステップごとに、案を示す → OK → 実行 → 確認 → 1コミット。完了したら `[x]` にする。

### Step 1: restore に emacs-nw ターゲットを足す [x]

- 対象: restore の `Makefile`
- 内容: P1 限定の `emacs-nw` ターゲットを新設し、emacs-nw を clone する。`github` は変えず、`all` には入れない。GUI 環境の復元と動作確認が済んでから、単独で `make emacs-nw` を実行する
- 確認済み: P1 で `make -n emacs-nw` が、期待どおりに出た。サブ機では何もしない

### Step 2: emacs-nw の Makefile に gsettings のターゲットを足す [x]

- 対象: `emacs-nw/Makefile`（先に現在の内容を確認する）
- 内容: ターゲット名は `term-setup`（`##` のコメント付き）。次の2つを実行する
  - `menu-accelerator-enabled false`
  - 既定プロファイルの `scrollbar-policy never`（UUID は `gsettings get org.gnome.Terminal.ProfilesList default` で取る。Makefile では `$` を重ねる）
- 確認済み: `make term-setup` のあと、`menu-accelerator-enabled` が `false`、`scrollbar-policy` が `'never'`
- 実行順: dotfiles の `dracula-theme` が先、`term-setup` が後

### Step 3: README の置き場所を、リポジトリ直下に統一する [ ]

- 古い直下の `README.md` を `git rm` する
- `.emacs.d/README.md` を、`git mv` で直下の `README.md` に移す
- `.gitignore` は確認済み: ホワイトリストは `.emacs.d/` の中だけに効き、直下の `README.md` と `docs/` は、許可の追加が不要。移動後は `!.emacs.d/README.md` の行が使われなくなる（消してもよい）
- 確認: `git status` で、移動として認識されている

### Step 4: README の内容を直す [ ]

- 1.4: 理念を明記する（GUI 側は TTY のために変更しない。例外は `pkill` と restore の `emacs-nw` ターゲットの追加）
- 9.1: 「新しいファイルは `.gitignore` に1行足す」は、`.emacs.d/` の中だけの話に直す。直下のファイルは、足さなくても管理される
- 6.3: UUID が環境ごとに違うという記述を直す（`dracula.dconf` では固定）。`term-setup` を使う手順に置き換える。`dracula-theme` を再実行すると設定が消えることを書く
- 6.3 と 8: 「同じプロファイルの他の端末も大きくなる」の説明は残す。darkroom 中に TTY が止められたとき、フォントが戻らない場合の復旧も、1〜2行で書く（次の TTY 起動で戻る。すぐ戻すなら `gsettings set ... font 'Monospace 18'`）
- 復元手順: 次の順序を、1か所にまとめる。GUI 環境の復元と確認が済んでから、TTY 版に進む
  1. restore の `env-restore`、`ssh-setup`、`make all`（dotfiles などの clone）
  2. dotfiles の `make baseinstall`（`emacs-start` を含む）と、`make init`（`~/.emacs.d` の symlink）
  3. `emacs-stable`（Emacs 31.1 のビルド。手動）
  4. dotfiles の `dracula-theme`（手動）
  5. GUI 環境の動作確認
  6. restore の `make emacs-nw`（emacs-nw の clone）
  7. emacs-nw の `make term-setup`
  8. 再ログイン（desktop の反映）
- 復元手順に、手作業の項目を足す: Keychron の変換・無変換マクロ、KeePassXC の自動入力を `Ctrl+Shift+K` に変える設定
- メジャーバージョンを上げたとき: emacs-nw の `elpa/` と `.elc` を消す手順を書く（`emacs-stable` は GUI 側しか消さない）
- 「7. GUI 版への依存」に、dotfiles の clone と `make init` が先に必要なことを1行足す

### Step 5: 動作確認 [ ]

- `grep` による汚染の確認（README の「9.2」）
- dotfiles リポジトリで `git status` が clean
- 専用端末から TTY 版を起動し、`C-h v user-emacs-directory` が emacs-nw を指す
- F13 を押して `C-h l` で `<f13>` と出る
- 起動直後（何もしない状態）で F8 を押し、darkroom でフォントが大きくなる

### Step 6: changelog [ ]

- `changelog-YYYYMMDD.md` を、決められた形式で作る（正しかった経路だけ）

## 5. 見送り

| 項目 | 理由 | 見直す条件 |
|------|------|------|
| TTY 専用の gnome-terminal プロファイル | 効果が小さく、`dracula-theme` で消えると TTY が起動しなくなるリスクがある | 普段使いの端末のフォントが大きいまま残り、実際に困ったとき |
| GUI のスクリプト4つの複製 | 理念に合わない（共有で許容） | GUI 側の移動・改名で、TTY が壊れたとき |
| `pkill` の方針変更 | 排他は、意図した例外 | データの破損が起きたとき |
| Keychron と `C-c b` の見直し | 共有の問題とは別 | — |
| `emacs-stable` の変更 | GUI 側を触らない | — |
| desktop と `.service` の emacs-nw への移動 | GUI のリポジトリを触らずに済む現状を維持 | — |
| サブ機で `emacs-term.desktop` を張らない | 害が少ない | 気になったとき |
| `elisp/` の未使用ファイル（`dashboard-*-widget.el`）の削除 | 緊急ではない | 気になったとき |

## 6. 未確認の項目（旧 PLAN.md より。困っていなければ、そのまま）

- truecolor の有無（`M-: (display-color-cells)`）
- `‘` `’` の表示崩れ（曖昧幅文字の扱い）
- GUI 側 `02-git.el` の冒頭コメント、`03-evil.el` の `lisp-interaction-mode` のコメントアウト

## 7. 作業中に分かったこと

- darkroom に、起動直後の F8 でエラーになる不具合があった。`text-scale-mode-step` は face-remap の読み込み後にしか定義されないため。倍率を 1.2 の数値にして修正済み（`90-darkroom.el`）。使い込んだセッションだけで確かめていたので、見逃していた。確認は、起動直後の状態で行う

## 8. 再開メモ

- Step 1・2 は完了。次は Step 3 から
- 新しいセッションでは、次を渡す: この計画書、`README.md`、`emacs-nw/Makefile`、restore の `Makefile`
- 作業の前に、各ステップの「案 → OK」の手順を守る
- Makefile は、シンプルに書く。`?=` は使わず `=`。防御的なコードは入れない
