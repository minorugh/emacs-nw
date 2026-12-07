;;; 00-term.el --- Settings only for the terminal version. -*- lexical-binding: t -*-
;;; Commentary:
;; Everything that exists only in emacs-nw lives here.
;; The mapping from GUI keys to terminal keys is in .emacs.d/README.md (section 3).
;;; Code:
;; (setq debug-on-error t)

;; ============================================================
;;  Ambiguous Width  (記号とアイコンの文字幅を、端末と Emacs でそろえる)
;; ============================================================
;; gnome-terminal では、◎ などの記号文字が「曖昧幅」の文字と判定される。
;; 曖昧幅を半角と全角のどちらで描くかは、設定の「互換性」→「曖昧幅の文字」で決める。
;; Emacs は ◎ を 2 セル (全角) と数えるので、端末も「全角」にしてある。
;; そろえないと、◎ の次の文字が重なって表示される。
;;
;; ただし、doom-modeline のアイコンに使われる文字 (Nerd Font の私用領域) も曖昧幅なので、
;; 端末を全角にすると、アイコンも 2 セルで描かれる。
;; Emacs はこれを 1 セルと数えるため、モードラインの幅の計算がずれて、表示が崩れる。
;; そこで、アイコンの文字を Emacs でも 2 セルと数えるようにして、端末にそろえる。
;;   U+E000   - U+F8FF   基本の私用領域
;;   U+F0000  - U+FFFFD  補助の私用領域

(set-char-table-range char-width-table '(#xE000 . #xF8FF) 2)
(set-char-table-range char-width-table '(#xF0000 . #xFFFFD) 2)

;; ============================================================
;;  Clipboard  (share the kill-ring with the X clipboard via xclip)
;; ============================================================

(defun my-xclip-copy (text)
  "Send TEXT to the X clipboard with xclip."
  (let* ((process-connection-type nil)
         (proc (start-process "xclip" nil "xclip" "-selection" "clipboard")))
    (process-send-string proc text)
    (process-send-eof proc)))

(defun my-xclip-paste ()
  "Return the X clipboard text, or nil if it is empty or already the latest kill."
  (let ((text (with-temp-buffer
                (call-process "xclip" nil '(t nil) nil "-o" "-selection" "clipboard")
                (buffer-string))))
    (unless (or (string= text "") (string= text (car kill-ring)))
      text)))

(setq interprogram-cut-function   #'my-xclip-copy
      interprogram-paste-function #'my-xclip-paste)

;; ============================================================
;;  Window Title  (let Emacs set the gnome-terminal title)
;; ============================================================

(setq xterm-set-window-title t)
(setq frame-title-format '("%b - GNU Emacs (TTY) at " system-name))


;; ============================================================
;;  F13 / F14  (make F13 and F14 usable in the terminal)
;; ============================================================
;; 目的
;;   GUI 版と同じ F13 で、mozc の起動・切り替え(my-toggle-input-method)を行う。
;;   Keychron の F13 を F10 に変えると他のアプリにも効くので、キーボードは変えない。
;;
;; 仕組み(3つの部品でできている)
;;   1. emacs-nw-start.sh が専用 app-id (local.emacsnw.Terminal) の gnome-terminal を起動する。
;;      この端末のサーバーは D-Bus のサービス定義で GTK_IM_MODULE=gtk-im-context-simple
;;      として起動するので、F13 は fcitx に取られず端末まで届く。
;;      (定義は emacs-nw の .local/share/dbus-1/services/、Makefile の setup で symlink)
;;   2. 端末は F13 を ESC [ 2 5 ~ という文字の並びで Emacs に送る。
;;      Emacs はこの並びを <f13> と解釈しないので、下の input-decode-map で読み替える。
;;      読み替えがないと、ESC と [ 2 5 ~ に分かれて処理され、F1 のヘルプ画面などが開く。
;;   3. 読み替えた <f13> を、07-mozc.el の :bind* で my-toggle-input-method に割り当てる。
;;
;; 注意
;;   - 通常の gnome-terminal から Emacs を起動すると、F13 は fcitx に取られて Emacs に届かない。
;;     必ず emacs-nw-start.sh (emacs-term.desktop) から起動する。
;;   - 確認方法: F13 を押して C-h l (view-lossage)。<f13> でなく ESC [ 2 5 ~ と出たら未解釈。

(define-key input-decode-map "\e[25~" [f13])
(define-key input-decode-map "\e[26~" [f14])

;; 注) 他の F キーも、同じ方法で tty から使える。
;;   - F13 (ESC [ 25 ~) と F14 (ESC [ 26 ~) は動作確認済み
;;   - F15 以降は、xterm の規則なら F15=28、F16=29、F17=31、F18=32、F19=33、F20=34 (未確認)
;;   - F21〜F24 は端末によって並びが違うので、定義する前に C-h l で実際の並びを確かめる
;;   - 足すときは F13 と同じ形で1行: (define-key input-decode-map "\e[28~" [f15])


;; ============================================================
;;  Dired  (copy files dropped from the file manager)
;; ============================================================
;; 端末にファイルをドロップすると、シェル流にクォートされたパスが貼り付けとして届く。
;; dired では、それを現在のディレクトリへコピーする。実在しないパスなら何もしない。
;; 上書きの確認はポップアップ（マウスで選ぶ）のまま。ドロップ直後はフォーカスが Thunar に残り、キー入力は届かない。

(defun my-dired-paste-parse (text)
  "Return the file names in TEXT, each quoted the way gnome-terminal pastes it."
  (let (files)
    (with-temp-buffer
      (insert text)
      (goto-char (point-min))
      (while (re-search-forward "'\\(\\(?:[^']\\|'\\\\''\\)*\\)'" nil t)
        (push (replace-regexp-in-string "'\\\\''" "'" (match-string 1)) files)))
    (nreverse files)))

(defun my-dired-paste-files (event)
  "Copy the files named in the pasted text of EVENT into the Dired directory."
  (interactive "e")
  (let ((files (my-dired-paste-parse (nth 1 event)))
        (dir (dired-current-directory))
        (count 0))
    (if (not (and files (seq-every-p #'file-exists-p files)))
        (message "ファイルではありません: %S" files)
      (dolist (file files)
        (let ((dest (expand-file-name (file-name-nondirectory (directory-file-name file)) dir)))
          (when (or (not (file-exists-p dest))
                    (y-or-n-p (format "%s は存在します。上書きしますか? " (file-name-nondirectory dest))))
            (if (file-directory-p file)
                (copy-directory file dest t t t)
              (copy-file file dest t))
            (setq count (1+ count)))))
      (revert-buffer)
      (message "%d 個をコピーしました" count))))

(with-eval-after-load 'dired
  (define-key dired-mode-map [xterm-paste] #'my-dired-paste-files))


;; Local Variables:
;; byte-compile-warnings: (not free-vars unresolved)
;; End:
;;; 00-term.el ends here
