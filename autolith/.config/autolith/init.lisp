(in-package #:autolith)

;; Portable defaults. Keep these settings in sync with intended /settings changes.
(setf (config :model) "gpt-6.2-sol"
      (config :reasoning-effort) "low"
      (config :reasoning-traces-p) t
      (config :simple-technical-english-p) nil)
