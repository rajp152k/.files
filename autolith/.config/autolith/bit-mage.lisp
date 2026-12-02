(in-package #:autolith)

(defun bit-mage-style-table ()
  "Use Bit-Mage colors for Autolith's semantic terminal roles."
  (let ((green (hex-color "#00ff00"))
        (ink (hex-color "#22dd22"))
        (violet (hex-color "#bc8cff"))
        (selection (hex-color "#2a0040"))
        (surface (hex-color "#0d100d"))
        (cyan (hex-color "#00ffff"))
        (amber (hex-color "#ffaf00"))
        (red (hex-color "#ff5f5f"))
        (muted (hex-color "#808080")))
    (append
     (terminal--style-table
      `((:brand (:foreground ,green :bold t))
        (:user (:foreground ,green :bold t))
        (:strong (:foreground ,green :bold t))
        (:selected (:foreground ,ink :background ,selection :bold t))
        (:surface (:background ,surface))
        (:surface-code (:background ,surface))
        (:surface-diff-add (:foreground ,green :background ,(hex-color "#003b00")))
        (:surface-diff-remove (:foreground ,red :background ,(hex-color "#3b1010")))
        (:notice (:foreground ,amber))
        (:failure (:foreground ,red :bold t))
        (:sidebar-workspace (:foreground ,violet :bold t))
        (:sidebar-action (:foreground ,cyan :underline t))
        (:code (:foreground ,cyan))
        (:syntax-comment (:foreground ,muted))
        (:syntax-keyword (:foreground ,violet))
        (:syntax-heading (:foreground ,violet :bold t))
        (:link (:foreground ,cyan :underline t))))
     (loop for (name foreground bold) in
           `((:status-plain ,ink nil) (:status-dim ,muted nil)
             (:status-accent ,violet t) (:status-model ,cyan t)
             (:status-effort ,amber t) (:status-branch ,green t)
             (:compaction-label ,violet t) (:status-progress-track ,muted nil)
             (:status-progress-fill ,green t))
           collect (cons name (make-style :foreground foreground :background surface :bold bold)))
     (terminal-style-table-autolith))))

;; Keep terminal defaults under Ghostty/tmux control, unlike Almighty.
(setf *terminal-themes*
      (append (remove :bit-mage *terminal-themes* :key #'terminal-theme-name)
              (list (make-terminal-theme :name :bit-mage :style-table (bit-mage-style-table)))))

(define-application-command user-bit-mage-command
    (:name "bit-mage"
     :argument "[:bit-mage | :autolith | :almighty]"
     :description "switch terminal themes for this session"
     :tip "Use (bit-mage) to apply the theme, or (bit-mage :autolith) to restore the default."
     :busy-behavior :hold
     :terminal-behavior :shared
     :callable t)
    (application &optional (theme :bit-mage))
  ;; The native setting validates before init loads, so don't persist a custom keyword.
  (if (and (slot-boundp application 'ui) (application-ui application))
      (terminal-ui-set-theme (application-ui application) theme)
      (terminal-theme-install theme))
  :continue)
