(in-package #:autolith)

;; Portable defaults. Keep these settings in sync with intended /settings changes.
(setf (config :model) "gpt-6.2-sol"
      (config :reasoning-effort) "low"
      (config :reasoning-traces-p) t
      (config :simple-technical-english-p) nil)

;; Default to Full Access for Autolith launches that load this config.
(setf (config :permission-mode) :full-access)
