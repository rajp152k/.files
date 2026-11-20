(in-package #:autolith)

(defvar *tmux-ready-notification-installed-p* nil)

(defun tmux-ready-notification--sanitize (text)
  (let* ((cleaned
           (map 'string
                (lambda (character)
                  (cond
                    ((or (char< character #\Space)
                         (char= character #\Rubout)) #\Space)
                    ((char= character #\;) #\,)
                    (t character)))
                text))
         (trimmed (string-trim '(#\Space #\Tab #\Newline #\Return) cleaned)))
    (subseq trimmed 0 (min 200 (length trimmed)))))

(defun tmux-ready-notification--client-form (identifier)
  "Return a self-contained popup form for the terminal client's image."
  `(let ((pane (uiop:getenv "TMUX_PANE")))
     (when (and (uiop:getenv "TMUX") pane)
       (bordeaux-threads:make-thread
        (lambda ()
          (handler-case
              (let* ((location
                       (multiple-value-bind (output errors status)
                           (uiop:run-program
                            (list "tmux" "display-message" "-p" "-t" pane "#S:#I.#W")
                            :output :string :error-output :string :ignore-error-status t)
                         (declare (ignore errors))
                         (when (eql status 0)
                           (let ((clean (map 'string
                                             (lambda (character)
                                               (if (or (char< character #\Space)
                                                       (char= character #\Rubout))
                                                   #\Space
                                                   character))
                                             output)))
                             (string-trim '(#\Space)
                                          (subseq clean 0 (min 200 (length clean))))))))
                     (message (format nil "Ready for input - Localgroup ID: ~A~@[ - ~A~]"
                                      ,identifier location)))
                (uiop:run-program
                 (list "tmux" "display-popup" "-t" pane "-E" "-w" "50" "-h" "5"
                       "-x" "R" "-y" "0" "-T" ,(format nil "Autolith ~A" identifier)
                       "-e" (concatenate 'string "AUTOLITH_TMUX_READY_MESSAGE=" message)
                       "printf '%s\\n\\nPress any key to dismiss.' \"$AUTOLITH_TMUX_READY_MESSAGE\"; old_stty=$(stty -g); trap 'stty \"$old_stty\"' EXIT HUP INT TERM; stty -icanon -echo min 1 time 0; dd bs=1 count=1 >/dev/null 2>&1;")
                 :output nil :error-output nil :ignore-error-status t))
            (serious-condition () nil)))
        :name "Autolith tmux ready notification"))
     nil))

(defun tmux-ready-notification--send (application)
  "Run the popup in the controlling client, never in the server's terminal."
  (let ((controller (application-controlling-client application)))
    (when (and controller
               (eq (channel-client-attachment controller)
                   (application-evaluating-attachment application)))
      (let* ((identifier
               (tmux-ready-notification--sanitize
                (image-daemon:session-identifier-display
                 (conversation-identifier (application-conversation application)))))
             (form (tmux-ready-notification--client-form identifier)))
        (let ((*client-evaluation-seconds* 2))
          (application-evaluate-on-client
           application
           (list (with-standard-io-syntax
                   (let ((*package* (find-package :autolith))
                         (*print-readably* t))
                     (write-to-string form))))))))))


(defun tmux-ready-notification-install ()
  "Show the tmux popup after each completed top-level user turn."
  (unless *tmux-ready-notification-installed-p*
    (let ((original (symbol-function 'application--run-turn)))
      (setf (symbol-function 'application--run-turn)
            (lambda (application content &rest arguments)
              (prog1 (apply original application content arguments)
                (unless (or (getf arguments :continuation-p)
                            (getf arguments :operation-request))
                  (handler-case
                      (tmux-ready-notification--send application)
                    (serious-condition () nil))))))
      (setf *tmux-ready-notification-installed-p* t)))
  nil)


(tmux-ready-notification-install)
