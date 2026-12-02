(in-package #:autolith)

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
                    (channel (ignore-errors (world-channel-find (world-load configuration) id)))
                    (label (or (and channel (channel-title channel))
                               (conversation-title conversation) id)))
               (uiop:run-program (list (namestring program) "show" label)
                                 :output nil :error-output nil)))))
       :name "Autolith completion toast"))))
