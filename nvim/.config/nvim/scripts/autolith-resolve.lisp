;;;; Resolve an Autolith handle without opening its conversation.
;;;; Run via `autolith client -- sbcl --script autolith-resolve.lisp @handle`.

(require :sb-bsd-sockets)

(defvar *resolve-stage* "reading the endpoint")

(defun read-frame (stream)
  (let ((size 0))
    (dotimes (i 4)
      (setf size (+ (ash size 8) (read-byte stream))))
    (unless (<= 1 size (* 64 1024))
      (error "Unexpected frame length."))
    (let ((bytes (make-array size :element-type '(unsigned-byte 8))))
      (unless (= size (read-sequence bytes stream))
        (error "Incomplete frame."))
      (with-standard-io-syntax
        (let ((*read-eval* nil))
          (read-from-string (sb-ext:octets-to-string bytes :external-format :utf-8)))))))

(defun write-frame (stream frame)
  (let* ((text (with-standard-io-syntax
                 (let ((*print-case* :downcase) (*print-readably* nil))
                   (prin1-to-string frame))))
         (bytes (sb-ext:string-to-octets text :external-format :utf-8)))
    (loop for shift in '(24 16 8 0)
          do (write-byte (ldb (byte 8 shift) (length bytes)) stream))
    (write-sequence bytes stream)
    (finish-output stream)))

(defun request (stream method id &rest fields)
  (write-frame stream (list* method :id id fields))
  (destructuring-bind (kind &rest reply) (read-frame stream)
    (unless (and (eq kind :reply) (eql (getf reply :id) id))
      (error "Unexpected world reply."))
    (values (getf reply :result) (getf reply :error))))

(defun resolve-handle (target endpoint)
  (destructuring-bind (kind &key host port token version server-id) endpoint
    (unless (and (eq kind :endpoint) (eql version 1) (equal host "127.0.0.1"))
      (error "Unsupported local world endpoint."))
    (setf *resolve-stage* "connecting to the local world")
    (let ((socket (make-instance 'sb-bsd-sockets:inet-socket :type :stream :protocol :tcp)))
      (unwind-protect
           (progn
             (sb-bsd-sockets:socket-connect socket #(127 0 0 1) port)
             (with-open-stream (stream (sb-bsd-sockets:socket-make-stream
                                        socket :input t :output t :element-type '(unsigned-byte 8)))
               (setf *resolve-stage* "authenticating the local world")
               (let ((hello (request stream :hello 1 :token token :versions '(1) :capabilities nil)))
                 (unless (and (eql (getf hello :version) 1) (equal (getf hello :server-id) server-id))
                   (error "Could not authenticate the local world.")))
               (setf *resolve-stage* "looking up the handle")
               (multiple-value-bind (result failure) (request stream :resolve 2 :designator target)
                 (when (eq (getf failure :code) :not-found)
                   (write-line "No Autolith conversation matches that handle." *error-output*)
                   (sb-ext:exit :code 2))
                 (let ((id (getf result :channel-id)))
                   (unless (and (stringp id) (plusp (length id)))
                     (error "Missing channel ID."))
                   id))))
        (sb-bsd-sockets:socket-close socket)))))

(handler-case
    (with-open-stream (input (sb-sys:make-fd-stream 0 :input t :element-type '(unsigned-byte 8)))
      (write-line (resolve-handle (second sb-ext:*posix-argv*) (read-frame input))))
  (error (condition)
    ;; Do not print a condition: it may contain the endpoint credentials.
    (format *error-output* "Autolith handle resolution failed while ~A (~A).~%" *resolve-stage* (type-of condition))
    (sb-ext:exit :code 1)))
