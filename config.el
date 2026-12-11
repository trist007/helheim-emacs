;;; config.el --- Personal configuration -*- lexical-binding: t; -*-

;; Hooks
(defun my/no-flymake-cc ()
  (remove-hook 'flymake-diagnostic-functions #'flymake-cc t))
(add-hook 'c-mode-hook #'my/no-flymake-cc)
(add-hook 'c++-mode-hook #'my/no-flymake-cc)

(defun my/c-indent-settings ()
  (setq-local c-basic-offset 2
              tab-width 2
              indent-tabs-mode nil)
  (c-set-offset 'inclass 2)
  (c-set-offset 'substatement-open 0)
  (c-set-offset 'inline-open 0)
  (c-set-offset 'block-open 0)
  (c-set-offset 'brace-list-open 0)
  (setq c-hanging-braces-alist
        '((substatement-open before after)
          (brace-list-open before after)
          (block-open before after)
          (defun-open before after)
          (class-open before after)
          (inline-open before after))))

(add-hook 'c-mode-hook #'my/c-indent-settings)

;; Prevent Helheim from enabling rainbow-delimiters-mode
(with-eval-after-load 'rainbow-delimiters
  (remove-hook 'prog-mode-hook #'rainbow-delimiters-mode)
  (remove-hook 'c-mode-common-hook #'rainbow-delimiters-mode))

(add-hook 'prog-mode-hook (lambda () (rainbow-delimiters-mode -1)) 90)
(add-hook 'c++-mode-hook #'my/c-indent-settings)

(add-hook 'emacs-startup-hook #'delete-other-windows)

(add-hook 'c-mode-hook
          (lambda ()
            (setq-local comment-start "// ")
            (setq-local comment-end "")))

(defun my/apply-font (&optional frame)
  "Apply font settings to FRAME if it is graphical."
  (when (display-graphic-p frame)
    (let* ((font "Cascadia Code")
           (spec (font-spec :family font :size 19.0 :weight 'normal)))
      (set-face-font 'default spec frame)
      (set-face-font 'fixed-pitch spec frame)
      (set-fontset-font t 'unicode font nil 'prepend))))

(my/apply-font)
(add-hook 'server-after-make-frame-hook #'my/apply-font)

(add-hook 'server-after-make-frame-hook
          (lambda () (bookmark-jump "wing-code")))

;; Disable elpaca from overwritting initial buffer choice
(add-hook 'elpaca-after-init-hook
          (lambda ()
            (when (require 'which-key-posframe nil t)
              (which-key-posframe-mode 1))))

;; Enable modules
(elpaca centaur-tabs
        (centaur-tabs-mode 1))

;; Global Keybinds
(keymap-global-set "C-," #'other-frame)
(keymap-global-set "C-c o f" #'make-frame)
(keymap-global-set "C-x k" #'kill-current-buffer)

;; Hel KeyBinds
(hel-keymap-set hel-normal-state-map "*" #'isearch-forward-symbol-at-point)
(hel-keymap-set hel-normal-state-map "C-e" #'end-of-line)

;; unassign F2 from eglot-rename
(with-eval-after-load 'eglot
  (keymap-unset eglot-mode-map "<normal-state> <f2>" t)
  (keymap-unset eglot-mode-map "<f2>" t))

(with-eval-after-load 'hel
  (keymap-unset hel-normal-state-map "<f2>" t)
  )

;; OS Specific Keybinds
(cond
 ((eq system-type 'windows-nt)
  (keymap-global-set "C-<tab>" #'centaur-tabs-forward)
  (keymap-global-set "C-S-<tab>" #'centaur-tabs-backward))
 ((eq system-type 'gnu/linux)
  (keymap-global-set "C-<tab>" #'centaur-tabs-forward)
  (keymap-global-set "C-S-<tab>" #'centaur-tabs-backward)
  (keymap-global-set "C-<iso-lefttab>" #'centaur-tabs-backward)
  (keymap-global-set "C-S-<iso-lefttab>" #'centaur-tabs-backward))
 ((eq system-type 'darwin)
  (keymap-global-set "C-<tab>" #'centaur-tabs-forward)
  (keymap-global-set "C-S-<tab>" #'centaur-tabs-backward)))

;; C Keybinds
(with-eval-after-load 'cc-mode
   (define-key c-mode-map (kbd "C-S-a") #'align))

;; Themes
(elpaca doom-themes
  (setq doom-themes-enable-italic nil)
  (load-theme 'doom-tokyo-night t)
  (my/apply-faces))

(add-hook 'enable-theme-functions #'my/apply-faces)

(which-function-mode 1)

(add-to-list 'major-mode-remap-alist '(c-mode . c-mode))
(add-to-list 'major-mode-remap-alist '(c++-mode . c++-mode))
(add-to-list 'auto-mode-alist '("\\.c\\'" . c-mode))
(add-to-list 'auto-mode-alist '("\\.h\\'" . c-mode))

(setq major-mode-remap-defaults
      (seq-remove (lambda (e) (memq (car e) '(c-mode c++-mode)))
                  major-mode-remap-defaults))

;; Emacs config

;; set Corfu's suggestions to have original case of function names
(with-eval-after-load 'dabbrev
        (setq dabbrev-case-fold-search nil
              dabbrev-case-replace nil))

;; increase magit's show recent commit entries
(setq magit-log-section-commit-count 100)

(defun my/hel-open-below ()
  "Open a new line below without auto-indenting."
  (interactive)
  (end-of-line)
  (newline)
  (hel-insert-state))

(defun my/hel-open-above ()
  "Open a new line above without auto-indenting."
  (interactive)
  (beginning-of-line)
  (open-line 1)
  (hel-insert-state))

(with-eval-after-load 'hel
  (keymap-unset hel-normal-state-map "<f2>" t)
  (hel-keymap-set hel-normal-state-map "o" #'my/hel-open-below)
  (hel-keymap-set hel-normal-state-map "O" #'my/hel-open-above))
;; case senstive LSP function names
(setq completion-ignore-case nil)
(setq read-file-name-completion-ignore-case nil)
(setq read-buffer-completion-ignore-case nil)

;; show function parameters
(add-hook 'eglot-managed-mode-hook
          (lambda ()
            (add-hook 'eldoc-documentation-functions #'eglot-signature-eldoc-function nil t))
          100)

;; Mode-line color follows Hel state
(defconst my/mode-line-colors
  '((normal . "#1e35ff")   ; blue
    (insert . "#782bff")   ; purple
    (select . "#2a703e"))) ; green

(defun my/update-mode-line-color (&rest _)
  "Set the `mode-line' background according to the current Hel state."
  (when (bound-and-true-p hel-mode)
    (let* ((kind (cond ((eq hel-state 'insert) 'insert)
                       ((bound-and-true-p hel--extend-selection) 'select)
                       (t 'normal)))
           (color (alist-get kind my/mode-line-colors)))
      (unless (equal (face-attribute 'mode-line :background nil t) color)
        (set-face-attribute 'mode-line nil :background color)
        (set-face-attribute 'pulse-highlight-start-face nil :background "#ff69b4")
        ))))

(add-hook 'post-command-hook #'my/update-mode-line-color)
(add-hook 'window-selection-change-functions #'my/update-mode-line-color)

;; disable magit-diff upon committing
(setq magit-commit-show-diff nil)

;; replace Class with Struct in which-function bar at top
(with-eval-after-load 'cc-menus
  (setq cc-imenu-c-generic-expression
        (mapcar (lambda (entry)
                  (if (equal (car entry) "Class")
                      (cons "Struct" (cdr entry))
                    entry))
                cc-imenu-c++-generic-expression)))

;; load bookmarks
(bookmark-load "C:/Users/Tristan/.config/emacs/var/bookmarks" t t)

;; Disable smooth scroll animation in hel (check `C-h v hel-smooth` if variable name differs)
(with-eval-after-load 'hel
  (setq hel-smooth-scroll nil))

;; Also disable Emacs 29+ built-in pixel-scroll animation if active
(pixel-scroll-precision-mode -1)

(defun my/enable-hel-normal-in-compilation (&rest _)
  "Ensure `hel-mode' is active in normal state inside compilation buffers."
  (when (derived-mode-p 'compilation-mode)
    (unless (bound-and-true-p hel-mode)
      (hel-mode 1))
    (unless (eq hel-state 'normal)
      (hel-normal-state))))

;; 1. Runs every time `M-x compile` or `recompile` re-initializes the buffer
(advice-add 'compilation-mode :after #'my/enable-hel-normal-in-compilation)

;; 2. Runs if switching windows/buffers causes `hel` to drop out of normal state
(add-hook 'window-selection-change-functions #'my/enable-hel-normal-in-compilation)

;; Disable the fill-column indicator everywhere
(global-display-fill-column-indicator-mode -1)
(remove-hook 'prog-mode-hook #'display-fill-column-indicator-mode)
(remove-hook 'text-mode-hook #'display-fill-column-indicator-mode)
(add-hook 'after-change-major-mode-hook
          (lambda () (display-fill-column-indicator-mode -1)))

(setq display-line-numbers-type t)
(setq woman-manpath '("//wsl$/CentOS/usr/share/man"
                      "//wsl$/CentOS/usr/local/share/man"
                      "//wsl$/CentOS/usr/share/locale/man"))

(defun my-woman (topic)
  "Look up TOPIC with woman in one shot."
  (interactive "sWoman topic: ")
  (woman topic))

(keymap-global-set "C-c w" #'my-woman)

;; Do not show red squares for trailing whitespace
(defun my/no-trailing-whitespace ()
  (setq-local show-trailing-whitespace nil))

(add-hook 'prog-mode-hook #'my/no-trailing-whitespace)
(add-hook 'c-mode-hook #'my/no-trailing-whitespace)
(add-hook 'c++-mode-hook #'my/no-trailing-whitespace)
(add-hook 'emacs-lisp-mode-hook #'my/no-trailing-whitespace)

;; C-k kill-line will work in minibuffer
;; C-k clears the minibuffer input; elsewhere it behaves as kill-line
(defun my/c-k-dwim ()
  (interactive)
  (if (minibufferp)
      (delete-minibuffer-contents)
    (call-interactively #'kill-line)))

(defun my/bind-minibuffer-c-k ()
  (dolist (map (list minibuffer-local-map
                     minibuffer-local-completion-map
                     minibuffer-local-must-match-map
                     minibuffer-local-filename-completion-map
                     (bound-and-true-p vertico-map)
                     (bound-and-true-p hel-insert-state-map)
                     (bound-and-true-p hel-normal-state-map)))
    (when (keymapp map)
      (keymap-set map "C-k" #'my/c-k-dwim))))

(add-hook 'elpaca-after-init-hook #'my/bind-minibuffer-c-k)

;; (dolist (map (list minibuffer-local-map
;;                    minibuffer-local-completion-map
;;                    minibuffer-local-must-match-map
;;                    minibuffer-local-filename-completion-map
;;                    (bound-and-true-p vertico-map)
;;                    (bound-and-true-p ivy-minibuffer-map)
;;                    (bound-and-true-p helm-map)))
;;   (when (keymapp map)
;;     (keymap-set map "C-k" #'delete-minibuffer-contents)))

;; Doxyfile
(add-to-list 'auto-mode-alist '("Doxyfile\\'" . conf-unix-mode))
(add-to-list 'auto-mode-alist '("\\.doxyfile\\'" . conf-unix-mode))

;; Compilation window
(add-to-list 'display-buffer-alist
             '("\\*compilation\\*"
               (display-buffer-in-side-window)
               (side . bottom)
               (slot . 1)
               (window-height . 0.25)))

(defun my/escape ()
  "Close popup-style windows at the bottom, otherwise quit."
  (interactive)
  (let ((closed nil))
    (dolist (name '("*compilation*" "*woman*" "*wing-run*" "*Warnings*" "*Messages*"))
      (when-let ((win (get-buffer-window name)))
        (ignore-errors (delete-window win))
        (setq closed t)))
    (unless closed (keyboard-quit))))

(with-eval-after-load 'hel
  (keymap-set hel-normal-state-map "<escape>" #'my/escape))

;; Wing
(defun my/wing-root ()
"Find the wing project's code/ dir by walking up from the current buffer."
(or (locate-dominating-file default-directory "build.bat")
    "C:/dev/wing/wing/code/")) ;; fallback

(defun my/wing-bin ()
  "Find the wing project's code/ dir by walking up from the current buffer."
  (or (locate-dominating-file default-directory "wing.exe")
      "C:/dev/wing/wing/bin/")) ;; fallback

(defun my/wing-compile (cmd)
  (let ((default-directory (my/wing-root)))
    (compile cmd)))

(defun my/piso-root ()
  "Find the wing project's code/ dir by walking up from the current buffer."
  (or (locate-dominating-file default-directory "piso.csproj")
      "C:/dev/wing/wing/tools/piso")) ;; fallback

(defvar my/devenv-path
  "C:/Program Files/Microsoft Visual Studio/2022/Community/Common7/IDE/devenv.exe")

(defconst my/wing-build-keys
'(("M-m"      . "build game")
  ("M-n"      . "debug d3d11")
  ("M-N"      . "debug vulkan")
  ("M-M"      . "build game2")
  ("C-M-m"    . "build game3")
  ("<f4>"     . "build engine")
  ("S-<f4>"   . "build engine2")
  ("S-<f5>"   . "build engine3")
  ("<f3>"     . "build main")
  ("S-<f3>"   . "build main2")
  ("<f1>"     . "clean")
  ("<f2>"     . "run d3d11")
  ("S-<f2>"   . "run vulkan")
  ("<f5>"     . "build platano")))

(with-eval-after-load 'cc-mode
  (dolist (map (list c-mode-map c++-mode-map))
    (pcase-dolist (`(,key . ,cmd) my/wing-build-keys)
      (keymap-set map key
                  (lambda () (interactive) (my/wing-compile cmd))))))

;; Startup
;; (setq initial-buffer-choice
;;       (lambda ()
;;         (or (ignore-errors
;;               (bookmark-jump "wing-code")
;;               (current-buffer))
;;             (get-scratch-buffer-create))))

;; Org Mode
(with-eval-after-load 'org
  (setq org-directory
        (if (eq system-type 'windows-nt) "C:/dev/org/" "~/dev/org/"))
  (setq org-src-fontify-natively t
        org-src-tab-acts-natively t)

  (let* ((dir (expand-file-name "gamedev/" org-directory))
         (default "* %?\n%U\n%a\n")
         (notes
          '(("e" "DoomEmacs note" "doomemacs")
            ("H" "Helheim note" "helheim")
            ("b" "Blender note" "blender")
            ("p" "SubstancePainter note" "substancepainter")
            ("x" "Graphics note" "graphics")
            ("P" "Performance note" "performance")
            ("c" "Collision note" "collision")
            ("f" "Phantom note" "phantom")
            ("r" "Reverse Engineering note" "reverseengineering")
            ("F" "Formulas note" "formulas")
            ("i" "MicroUI note" "microui")
            ("s" "Shader note" "shaders")
            ("t" "Troubleshooting note" "troubleshooting")
            ("G" "OpenGL note" "opengl")
            ("v" "Vulkan note" "vulkan")
            ("d" "D3D11 note" "d3d11")
            ("n" ".NET note" "dotnet")
            ("m" "Math note" "math")
            ("D" "DOS note" "dosdev")
            ("o" "Org note" "orgmode")
            ("w" "Wing note" "wing"
             "* %?\n%U\n%a\n**Tasks:** [/]\n  - [ ] ")
            ("C" "C note" "c")
            ("A" "Advanced C note" "advanced-c")
            ("+" "C++ note" "cpp")
            ("#" "C# note" "c-sharp")
            ("a" "Assembly note" "assembly")
            ("h" "Git note" "git")
            ("g" "Gotcha" "gotchas"))))
    (setq org-capture-templates
          (cons '("g" "Gamedev note...")
                (mapcar
                 (pcase-lambda (`(,key ,title ,file ,tmpl))
                   `(,(concat "g" key) ,title entry
                     (file+headline ,(concat dir file ".org") "Inbox")
                     ,(or tmpl default)))
                 notes)))))

(with-eval-after-load 'dired
  (remove-hook 'dired-mode-hook #'dired-omit-mode))

;; Notes
(defvar my/fixme-modes '(c++-mode c-mode asm-mode emacs-lisp-mode))

(defface font-lock-fixme-face     '((t :foreground "Yellow" :weight bold :underline t)) "TODO face.")
(defface font-lock-study-face     '((t :foreground "Yellow" :weight bold :underline t)) "STUDY face.")
(defface font-lock-important-face '((t :foreground "Yellow" :weight bold :underline t)) "IMPORTANT face.")
(defface font-lock-note-face      '((t :foreground "Red"    :weight bold :underline t)) "NOTE face.")

(dolist (mode my/fixme-modes)
  (font-lock-add-keywords
   mode
   '(("\\<\\(TODO\\)"      1 'font-lock-fixme-face t)
     ("\\<\\(STUDY\\)"     1 'font-lock-study-face t)
     ("\\<\\(IMPORTANT\\)" 1 'font-lock-important-face t)
     ("\\<\\(NOTE\\)"      1 'font-lock-note-face t))))

(with-eval-after-load 'hl-todo
  (setq hl-todo-keyword-faces
        (cons '("NOTE" . "Red")
              (assoc-delete-all "NOTE"
                                (assoc-delete-all "TODO" hl-todo-keyword-faces)))))

(defun my/insert-note-comment ()
  (interactive)
  (insert "// NOTE(trist007): "))

(defun my/insert-todo-comment ()
  "Insert a TODO tag."
  (interactive)
  (insert "// TODO(trist007): "))

(keymap-global-set "M-y" #'my/insert-note-comment)
(keymap-global-set "M-t" #'my/insert-todo-comment)

(add-hook 'eglot-managed-mode-hook
          (lambda () (eglot-inlay-hints-mode -1)))

;; Custom faces syntax highlighting
(dolist (mode '(c-mode c++-mode))
  (font-lock-add-keywords
   mode
   '(("\\<\\([A-Za-z_][A-Za-z0-9_]*\\)\\s-*(" 1 'font-lock-function-call-face))
   t))

(defun my/apply-faces (&rest _)
  (interactive)
  (set-face-attribute 'font-lock-function-call-face nil :slant 'normal)
  (custom-set-faces
   ;; tab bar
   ;;'(tab-line-mode ((t (:background "#b22222" :foreground "#ffffff" :weight bold))))
   '(mode-line ((t (:background "#b22222" :foreground "#ffffff" :weight bold))))

   ;; tab bar (centaur-tabs)
   '(centaur-tabs-default             ((t (:background "#b22222" :foreground "#ffffff"))))
   '(centaur-tabs-selected            ((t (:background "#b22222" :foreground "#ffffff" :weight bold))))
   '(centaur-tabs-unselected          ((t (:background "#4a0f0f" :foreground "#cccccc"))))
   '(centaur-tabs-selected-modified   ((t (:background "#b22222" :foreground "#ffff00" :weight bold))))
   '(centaur-tabs-unselected-modified ((t (:background "#4a0f0f" :foreground "#ffff00"))))
   '(centaur-tabs-active-bar-face     ((t (:background "#ffffff"))))
   
   ;; eglot
   '(eglot-highlight-symbol-face ((t :foreground "#ba55d3")))
   '(font-lock-constant-face       ((t :foreground "#adff2f")))
   '(font-lock-function-call-face  ((t :foreground "#1e90ff")))
   '(font-lock-type-face           ((t :foreground "#1e90ff")))
   
   ;; dired
   '(diredfl-number     ((t :foreground "#ba55d3")))
   '(diredfl-read-priv  ((t :foreground "#1e90ff")))
   '(diredfl-write-priv ((t :foreground "#a020f0")))
   '(diredfl-exec-priv  ((t :foreground "#00ff00")))

   ;; marginalia
   '(marginalia-file-priv-read  ((t :foreground "#1e90ff")))
   '(marginalia-file-priv-write ((t :foreground "#a020f0")))
   '(marginalia-file-priv-exec  ((t :foreground "#00ff00")))
   '(marginalia-number          ((t :foreground "#ba55d3")))
   '(marginalia-size            ((t :foreground "#ba55d3")))

   ;; doxygen keywords
   '(font-lock-doc-markup-face ((t :foreground "#ff0000")))

   ;; magit
   '(magit-branch-remote  ((t :foreground "#9370db")))
   '(magit-branch-current ((t :foreground "#9370db")))
   '(magit-branch-local   ((t :foreground "#ff0000")))))

;; Shader file syntax highlighting
(add-to-list 'auto-mode-alist '("\\.spvasm\\'" . asm-mode))
(display-time-mode 1)

(elpaca (hlsl-mode :host github :repo "xeechou/hlsl-mode.el")
  (dolist (pattern '("\\.hlsl\\'" "\\.fx\\'" "\\.fxh\\'" "\\.vs\\'" "\\.ps\\'"
                     "\\.hs\\'" "\\.ds\\'" "\\.cs\\'" "\\.ms\\'" "\\.as\\'"))
    (add-to-list 'auto-mode-alist (cons pattern 'hlsl-mode))))

(elpaca (slang-mode :host github :repo "k1ngst0m/slang-mode")
  (dolist (pattern '("\\.slang\\'" "\\.sl\\'" "\\.slangh\\'"))
    (add-to-list 'auto-mode-alist (cons pattern 'slang-mode))))

(elpaca (glsl-mode :host github :repo "jimhourihan/glsl-mode")
  (dolist (pattern '("\\.glsl\\'" "\\.vert\\'" "\\.frag\\'" "\\.geom\\'"
                     "\\.comp\\'" "\\.tesc\\'" "\\.tese\\'"))
    (add-to-list 'auto-mode-alist (cons pattern 'glsl-mode))))

;; custom-set-faces
(my/apply-faces)
