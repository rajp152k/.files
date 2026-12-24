(in-package #:autolith)

;; Portable defaults. Keep these settings in sync with intended /settings changes.
(setf (config :model) "gpt-6.2-sol"
      (config :reasoning-effort) "medium"
      (config :reasoning-traces-p) t
      (config :annealing-p) t)

;; skill root
(let ((skill-root (merge-pathnames ".files/skills/.agents/skills"
				   (user-homedir-pathname))))
  (pushnew skill-root (config :extra-skill-roots *user-init-configuration*)
	   :test #'equal))

(load (merge-pathnames "recon.lisp" *load-truename*))

(define-application-command user-bit-mage-command
    (:name "bit-mage"
     :static-options (:bit-mage :autolith :almighty)
     :description "switch terminal themes in the attached client"
     :tip "Use (bit-mage) to apply the theme, or (bit-mage :autolith) to restore the default."
     :help-topic :display
     :busy-behavior :execute
     :terminal-behavior :shared)
    (application &optional (theme :bit-mage))
  (check-type theme (member :bit-mage :autolith :almighty))
  ;; The renderer lives in the client, including for clients already attached.
  (let ((palette (merge-pathnames "bit-mage.lisp"
                                 (configuration-user-init-path
                                  (application-configuration application)))))
    (application-evaluate-on-client
     application
     (list (prin1-to-string
            `(progn
               (unless (fboundp 'bit-mage-select-theme)
                 (load ,(namestring palette)))
               (bit-mage-select-theme ,theme))))))
  (values :continue theme))

#+darwin
(load (merge-pathnames "completion-toast.lisp" *load-truename*))
