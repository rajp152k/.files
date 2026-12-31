(in-package #:autolith)

(defun gruvbox-status-styles ()
  "Gruvbox Light colors for the modeline below the transcript."
  (let ((background (hex-color "#1d2021" :fallback :black)))
    (append
     (loop for (name ink bold) in
           '((:status-plain "#f9f5d7" nil) (:status-dim "#f9f5d7" nil)
             (:status-accent "#fabd2f" t) (:status-model "#fabd2f" t)
             (:status-effort "#fe8019" t) (:status-branch "#f9f5d7" t)
             (:compaction-label "#fe8019" t) (:status-progress-track "#f9f5d7" nil)
             (:status-progress-fill "#fabd2f" t))
           collect (cons name (make-style :foreground (hex-color ink :fallback :white)
                                          :background background :bold bold)))
     (terminal--status-gradient (subseq *terminal-context-gradient-names* 0 6)
                                background :from "#f9f5d7" :to "#fabd2f")
     (rest (terminal--status-gradient (nthcdr 5 *terminal-context-gradient-names*)
                                      background :from "#fabd2f" :to "#fb4934"))
     (terminal--status-gradient *terminal-annealing-fade-names* background
                                :from "#f9f5d7" :to "#fabd2f" :bold t))))

(defun gruvbox-status-p ()
  (let* ((xdg (uiop:getenv "XDG_CONFIG_HOME"))
         (root (if (and xdg (plusp (length xdg)))
                   (uiop:ensure-directory-pathname xdg)
                   (merge-pathnames ".config/" (user-homedir-pathname)))))
    (not (ignore-errors
           (with-open-file (stream (merge-pathnames "ghostty/active-theme.conf" root)
                                   :if-does-not-exist nil)
             (and stream (equal (read-line stream nil) "theme = bit-mage")))))))

;; Remove the wrapper from clients that loaded the previous palette.
(sb-int:unencapsulate 'terminal-ui--status-row-at 'solarized-status)
(sb-int:unencapsulate 'terminal-ui--status-row-at 'gruvbox-status)
(let ((styles (gruvbox-status-styles)) (base nil) (overlay nil)
      (next-check 0) (light-p nil))
  (sb-int:encapsulate
   'terminal-ui--status-row-at 'gruvbox-status
   (lambda (render &rest arguments)
     (let ((now (get-internal-real-time)))
       (when (>= now next-check)
         (setf next-check (+ now (ceiling internal-time-units-per-second 4))
                light-p (gruvbox-status-p))))
     ;; Preserve the native theme and restore its style table in Bit-Mage.
     (unless (eq *terminal-style-table* overlay)
       (setf base *terminal-style-table* overlay (append styles base)))
     (setf *terminal-style-table* (if light-p overlay base))
     (apply render arguments))))
