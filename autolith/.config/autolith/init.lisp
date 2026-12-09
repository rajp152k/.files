(in-package #:autolith)

;; Portable defaults. Keep these settings in sync with intended /settings changes.
(setf (config :model) "gpt-6.2-sol"
      (config :reasoning-effort) "medium"
      (config :reasoning-traces-p) t
      (config :annealing-p) t
      (config :simple-technical-english-p) nil)

;; skill root
(let ((skill-root (merge-pathnames ".files/skills/.agents/skills"
				   (user-homedir-pathname))))
  (pushnew skill-root (config :extra-skill-roots *user-init-configuration*)
	   :test #'equal))

(load (merge-pathnames "recon.lisp" *load-truename*))
(load (merge-pathnames "bit-mage.lisp" *load-truename*))

#+darwin
(load (merge-pathnames "completion-toast.lisp" *load-truename*))
