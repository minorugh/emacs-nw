;;; 90-darkroom.el --- Distraction-free writing mode (built on darkroom.el) -*- lexical-binding: t -*-
;;; Commentary:
;;
;; [emacs-nw] GUI 版との違い: gsettings で gnome-terminal のフォントを拡大する（TTY では text-scale が効かないため）
;;
;; mutt/markdown/howmなどtext-mode系の日本語文章作成バッファ専用.
;; darkroom-outではline-num/spacingをtext-mode-hookの既定値に固定復元するため、
;; prog-mode系バッファでの使用は想定していない.
;;
;;; Code:
;; (setq debug-on-error t)

(defvar-local my-darkroom-saved-state nil
  "UI state saved by `my-darkroom-in', restored by `my-darkroom-out'.")

(defvar my-darkroom-term-font-base "Monospace 18"
  "Base font of the gnome-terminal profile.")

(defun my-darkroom-term-schema ()
  "Return the dconf path of the default gnome-terminal profile."
  (concat "org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:"
          (string-trim
           (car (process-lines "gsettings" "get" "org.gnome.Terminal.ProfilesList" "default"))
           "'" "'")
          "/"))

(defun my-darkroom-term-font-set (font)
  "Set the gnome-terminal profile font to FONT via gsettings."
  (call-process "gsettings" nil nil nil "set" (my-darkroom-term-schema) "font" font))

(defun my-darkroom-term-font-scaled (font)
  "Return FONT with its size scaled by `darkroom-text-scale-increase'."
  (let* ((pos (string-match " [0-9.]+$" font))
         (name (substring font 0 pos))
         (size (string-to-number (substring font (1+ pos)))))
    (format "%s %d" name
            (round (* size (expt 1.2 darkroom-text-scale-increase))))))

(defun my-darkroom-term-font-restore ()
  "Restore the gnome-terminal font to `my-darkroom-term-font-base'."
  (my-darkroom-term-font-set my-darkroom-term-font-base))

(add-hook 'emacs-startup-hook #'my-darkroom-term-font-restore)
(add-hook 'kill-emacs-hook #'my-darkroom-term-font-restore)

(leaf darkroom
  :ensure t
  :doc "Remove visual distractions and focus on writing."
  :config
  (defun my-darkroom-in ()
    "Enter distraction-free mode, remembering the current UI state."
    (interactive)
    (setq-local my-darkroom-saved-state
                (list :line-num (bound-and-true-p display-line-numbers-mode)
                      :whitespace (bound-and-true-p whitespace-mode)
                      :spacing line-spacing))
    (display-line-numbers-mode 0)
    (whitespace-mode -1)
    (setq-local line-spacing 0.2)
    (setq-local darkroom-margins 'darkroom-guess-margins)
    (setq-local darkroom-text-scale-increase 2)
    (my-darkroom-term-font-set (my-darkroom-term-font-scaled my-darkroom-term-font-base))
    (darkroom-mode 1)
    (evil-normal-state))

  (defun my-darkroom-out ()
    "Leave distraction-free mode, restoring the UI state saved by `my-darkroom-in'."
    (interactive)
    (darkroom-mode 0)
    (my-darkroom-term-font-restore)
    (setq text-scale-mode-amount 0)
    (display-line-numbers-mode (if (plist-get my-darkroom-saved-state :line-num) 1 0))
    (whitespace-mode (if (plist-get my-darkroom-saved-state :whitespace) 1 0))
    (setq-local line-spacing (plist-get my-darkroom-saved-state :spacing))
    (deactivate-input-method)
    (setq evil-input-method nil)
    (evil-normal-state))

  (defun my-darkroom-toggle ()
    "Toggle distraction-free mode. Bound to F8 in 07-functions.el."
    (interactive)
    (if (bound-and-true-p darkroom-mode)
        (my-darkroom-out)
      (my-darkroom-in))))


;; Local Variables:
;; byte-compile-warnings: (not free-vars unresolved make-local)
;; End:
;;; 90-darkroom.el ends here
