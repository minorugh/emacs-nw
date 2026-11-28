;;; 01-term.el --- Settings only for the terminal version. -*- lexical-binding: t -*-
;;; Commentary:
;; Everything that exists only in emacs-nw lives here.
;; The mapping from GUI keys to terminal keys is in docs/PLAN.md.
;;; Code:
;; (setq debug-on-error t)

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
;;  Keys
;; ============================================================

(keymap-global-set "C-x j" #'dired-jump)
(keymap-global-set "M-c"   #'kill-ring-save)
(keymap-global-set "M-v"   #'yank)

;; ============================================================
;;  F13  (make F13 usable in the terminal)
;; ============================================================
;; 目的
;;   GUI 版と同じ F13 で、mozc の起動・切り替え(my-toggle-input-method)を行う。
;;   Keychron の F13 を F10 に変えると他のアプリにも効くので、キーボードは変えない。
;;
;; 仕組み(3つの部品でできている)
;;   1. emacs-nw-start.sh が専用 app-id (local.emacsnw.Terminal) の gnome-terminal を起動する。
;;      この端末のサーバーは D-Bus のサービス定義で GTK_IM_MODULE=gtk-im-context-simple
;;      として起動するので、F13 は fcitx に取られず端末まで届く。
;;      (定義は dotfiles の .local/share/dbus-1/services/、Makefile の emacs-start で symlink)
;;   2. 端末は F13 を ESC [ 2 5 ~ という文字の並びで Emacs に送る。
;;      Emacs はこの並びを <f13> と解釈しないので、下の input-decode-map で読み替える。
;;      読み替えがないと、ESC と [ 2 5 ~ に分かれて処理され、F1 のヘルプ画面などが開く。
;;   3. 読み替えた <f13> を、07-mozc.el の :bind* で my-toggle-input-method に割り当てる。
;;
;; 注意
;;   - 通常の gnome-terminal から Emacs を起動すると、F13 は fcitx に取られて Emacs に届かない。
;;     必ず emacs-nw-start.sh (emacs-term.desktop) から起動する。
;;   - 確認方法: F13 を押して C-h l (view-lossage)。<f13> でなく ESC [ 2 5 ~ と出たら未解釈。
;;   - F10 の割り当て (07-mozc.el) は、F13 が使えない場合の保険として残してある。
(define-key input-decode-map "\e[25~" [f13])


;; Local Variables:
;; byte-compile-warnings: (not free-vars unresolved)
;; End:
;;; 01-term.el ends here
