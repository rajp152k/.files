(in-package #:autolith)

(load (merge-pathnames "bit-mage.lisp" *load-truename*))

(defun solarized-light-style-table ()
  (let* ((paper "#fdf6e3")
         (background (hex-color paper :fallback :white))
         (base (terminal-style-table-autolith)))
    (append
     (loop for (name ink bold) in
           '((:status-plain "#002b36" nil) (:status-dim "#16434f" nil)
             (:status-accent "#402064" t) (:status-model "#004b87" t)
             (:status-effort "#a42020" t) (:status-branch "#365400" t)
             (:compaction-label "#694600" t) (:status-progress-track "#16434f" nil)
             (:status-progress-fill "#005955" t))
           collect (cons name (make-style :foreground (hex-color ink :fallback :black)
                                          :background background :bold bold)))
     (terminal--status-gradient (subseq *terminal-context-gradient-names* 0 6)
                                background :from "#16434f" :to "#694600")
     (rest (terminal--status-gradient (nthcdr 5 *terminal-context-gradient-names*)
                                      background :from "#694600" :to "#a42020"))
     (terminal--status-gradient *terminal-annealing-fade-names* background
                                :from "#16434f" :to "#004b87" :bold t)
     base)))

(setf *terminal-themes*
      (cons (make-terminal-theme :name :solarized-light
                                 :style-table (solarized-light-style-table))
            (remove :solarized-light *terminal-themes* :key #'terminal-theme-name)))

(defun ghostty-terminal-preset ()
  (let* ((xdg (uiop:getenv "XDG_CONFIG_HOME"))
         (root (if (and xdg (plusp (length xdg)))
                   (uiop:ensure-directory-pathname xdg)
                   (merge-pathnames ".config/" (user-homedir-pathname))))
         (path (merge-pathnames "ghostty/active-theme.conf" root)))
    (if (ignore-errors
          (with-open-file (stream path :if-does-not-exist nil)
            (and stream (equal (read-line stream nil) "theme = bit-mage"))))
        :bit-mage
        :solarized-light)))

;; The stock boot screen only recognizes built-in theme names.
(sb-int:unencapsulate 'terminal-ui--boot-art 'ghostty-theme)
(sb-int:encapsulate
 'terminal-ui--boot-art 'ghostty-theme
 (lambda (render)
   (let ((*terminal-theme*
           (if (member (terminal-theme-name *terminal-theme*) '(:bit-mage :solarized-light))
               (terminal-theme-find :autolith)
               *terminal-theme*)))
     (funcall render))))
;; Read the toggle state on the render thread. A manual theme selection lasts
;; until the next Ghostty toggle. Rate-limit file reads during animation.
(let ((preset (ghostty-terminal-preset))
      (next-check 0))
  (terminal-theme-install preset)
  (sb-int:unencapsulate 'terminal-ui--status-row-at 'ghostty-theme)
  (sb-int:encapsulate
   'terminal-ui--status-row-at 'ghostty-theme
   (lambda (render &rest arguments)
     (let ((now (get-internal-real-time)))
       (when (>= now next-check)
         (setf next-check (+ now (ceiling internal-time-units-per-second 4)))
         (let ((current (ghostty-terminal-preset)))
           (unless (eq current preset)
             (terminal-theme-install current)
             (setf preset current)))))
     (apply render arguments))))
