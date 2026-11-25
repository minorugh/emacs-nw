;;; init.el --- emacs-nw Step 0.  -*- lexical-binding: t no-byte-compile: t -*-
;;; Commentary:

;; terminal 版 Emacs 用の最小設定。
;; emacs -nw --init-directory=~/src/github.com/minorugh/emacs-nw/.emacs.d

;;; Code:

(when (version< emacs-version "29.1")
  (error "This requires Emacs 29.1 and above!"))

;; Packages
(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")))

;; Encoding
(prefer-coding-system 'utf-8)

;; Better defaults
(setq-default bidi-display-reordering nil)
(setq inhibit-splash-screen t)
(setq make-backup-files nil)
(setq auto-save-default nil)
(setq auto-save-list-file-prefix nil)
(setq create-lockfiles nil)
(setq completion-ignore-case t)
(setq read-file-name-completion-ignore-case t)
(setq visible-bell nil)
(setq ring-bell-function 'ignore)
(setq select-enable-clipboard  t)
(fset 'yes-or-no-p 'y-or-n-p)

;; UI
(load-theme 'wombat t)
(menu-bar-mode -1)

;; Basic modes
(show-paren-mode 1)
(delete-selection-mode 1)
(global-auto-revert-mode 1)
(savehist-mode 1)
(setq savehist-file (locate-user-emacs-file "tmp/savehist"))

(setq-default show-trailing-whitespace t)
(setq scroll-preserve-screen-position t)
(setq electric-pair-inhibit-predicate 'electric-pair-conservative-inhibit)
(electric-pair-mode 1)

;; Use fido-mode
(fido-mode 1)
(fido-vertical-mode 1)
(setq dired-listing-switches "-alh --group-directories-first")
(setq default-directory user-emacs-directory)

;; Key modifiers to my liking
(keymap-global-set "M-w" #'clipboard-kill-ring-save)
(keymap-global-set "C-w" #'clipboard-kill-region)
(keymap-global-set "M-/" #'kill-current-buffer)
(keymap-global-set "M-_" #'undo-redo)
(keymap-global-set "C-x f" #'find-file)
(keymap-global-set "C-x j" #'dired-jump)

;;; init.el ends here
