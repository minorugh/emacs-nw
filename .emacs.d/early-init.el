;;; early-init.el --- Early initialization. -*- lexical-binding: t -*-
;;; Commentary:
;; Terminal (emacs -nw) version: font and window geometry belong to the terminal.
;; Package activation is deferred to init.el (see package-enable-at-startup).
;;; Code:
;; (setq debug-on-error t)

;; True when running on the primary machine.
;; Used for machine-specific configuration.
;; NOTE: 将来メイン機を変更した時はここを書き換えること。
(defconst my-main-machine-p (string= (system-name) "P1"))


;; ============================================================
;;  Startup Performance
;; ============================================================

;; Defer GC during startup; restored to 16MB in init.el's startup hook
(setq gc-cons-threshold most-positive-fixnum)

;; Disable JIT compilation to prevent background CPU spikes at startup
(setq native-comp-jit-compilation nil)

;; Skip automatic package activation; set `package-activate-all' in init.el
(setq package-enable-at-startup nil)

;; Always prefer newer source files to prevent stale .elc bugs
(setq load-prefer-newer t)

;; Inhibit frame resizing to improve UI snappiness
(setq frame-inhibit-implied-resize t)


;; ============================================================
;;  Language & Encoding
;; ============================================================

(set-language-environment "Japanese")
(prefer-coding-system 'utf-8)


;; ============================================================
;;  UI — Disable Early to Prevent Flicker
;; ============================================================

(push '(menu-bar-lines . 0) default-frame-alist)


;; ============================================================
;;  Splash Screen
;; ============================================================

(setq inhibit-startup-message t)
(setq inhibit-startup-screen  t)

;; Leave the initial buffer selection to dashboard (not loaded yet: *scratch*).
(setq initial-buffer-choice nil)


;; ============================================================
;;  Keep user-emacs-directory Clean
;; ============================================================

;; Prevent Customize from writing directly to init.el
(setq custom-file (locate-user-emacs-file "tmp/custom.el"))

;; Do not write X session files (session.<id>) into the user emacs directory.
(advice-add 'emacs-session-save :override #'ignore)


(provide 'early-init)
;;; early-init.el ends here
