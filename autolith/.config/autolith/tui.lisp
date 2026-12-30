(in-package #:autolith)

(defun solarized-status-styles ()
  "Colors for the modeline only, on a gray-beige strip below the transcript."
  (let ((background (hex-color "#ded8c9" :fallback :white)))
    (append
     (loop for (name ink bold) in
           '((:status-plain "#002b36" nil) (:status-dim "#16434f" nil)
             (:status-accent "#402064" t) (:status-model "#004b87" t)
             (:status-effort "#8b1818" t) (:status-branch "#365400" t)
             (:compaction-label "#694600" t) (:status-progress-track "#16434f" nil)
             (:status-progress-fill "#005955" t))
           collect (cons name (make-style :foreground (hex-color ink :fallback :black)
                                          :background background :bold bold)))
     (terminal--status-gradient (subseq *terminal-context-gradient-names* 0 6)
                                background :from "#16434f" :to "#694600")
     (rest (terminal--status-gradient (nthcdr 5 *terminal-context-gradient-names*)
                                      background :from "#694600" :to "#8b1818"))
     (terminal--status-gradient *terminal-annealing-fade-names* background
                                :from "#16434f" :to "#004b87" :bold t))))

(defun solarized-status-p ()
  (let* ((xdg (uiop:getenv "XDG_CONFIG_HOME"))
         (root (if (and xdg (plusp (length xdg)))
                   (uiop:ensure-directory-pathname xdg)
                   (merge-pathnames ".config/" (user-homedir-pathname)))))
    (not (ignore-errors
           (with-open-file (stream (merge-pathnames "ghostty/active-theme.conf" root)
                                   :if-does-not-exist nil)
             (and stream (equal (read-line stream nil) "theme = bit-mage")))))))

(sb-int:unencapsulate 'terminal-ui--status-row-at 'solarized-status)
(let ((styles (solarized-status-styles)) (base nil) (overlay nil)
      (next-check 0) (light-p nil))
  (sb-int:encapsulate
   'terminal-ui--status-row-at 'solarized-status
   (lambda (render &rest arguments)
     (let ((now (get-internal-real-time)))
       (when (>= now next-check)
         (setf next-check (+ now (ceiling internal-time-units-per-second 4))
               light-p (solarized-status-p))))
     ;; Preserve the native theme and restore its style table in Bit-Mage.
     (unless (eq *terminal-style-table* overlay)
       (setf base *terminal-style-table* overlay (append styles base)))
     (setf *terminal-style-table* (if light-p overlay base))
     (apply render arguments))))
