;;; 00-term.el --- Settings only for the terminal version. -*- lexical-binding: t -*-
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
;;  Keys  (C-/ arrives as C-_, so redo needs its own key)
;; ============================================================

(keymap-global-set "M-_"   #'undo-redo)
(keymap-global-set "C-x j" #'dired-jump)


;; Local Variables:
;; byte-compile-warnings: (not free-vars unresolved)
;; End:
;;; 00-term.el ends here
