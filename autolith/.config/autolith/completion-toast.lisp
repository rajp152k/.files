(in-package #:autolith)

#+darwin
(defun completion-toast-channel-label (configuration id)
  "Read the channel's current @handle, falling back to its display ID."
  (or (ignore-errors
        (let ((participant (world-participant-find (world-load configuration) id)))
          (and participant (participant-name participant))))
      (conversation-identifier-display id)))
#+darwin
(defmethod agent-turn-completion-details :after ((agent agent))
  ;; Both final-turn paths call this once. Keep desktop I/O off the agent thread.
  (ignore-errors
    (let ((program (merge-pathnames ".local/bin/autolith-toast" (user-homedir-pathname)))
          (conversation (agent-conversation agent))
          (configuration (agent-configuration agent)))
      (sb-thread:make-thread
       (lambda ()
         (ignore-errors
           (when (and conversation (probe-file program))
             (let* ((id (conversation-identifier conversation))
                     (label (completion-toast-channel-label configuration id)))
               (uiop:run-program (list (namestring program) "show" label)
                                 :output nil :error-output nil)))))
       :name "Autolith completion toast"))))
