#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  rs.sys.threads.shell
 |
 | Purpose:          Provide functionality somewhat like shell's "&"
 |		     in creating background jobs
 `------------------------------------------------------------------------|#

(define (run-in-bg thunk #optional name)
  (let ((err (current-error-port)))
    ;
    (define (bg-condition-handler (c <condition>) next)
      (format err "*** Error in background thread ~a ~s\n~a" 
              (current-thread) 
              name
              c)
      (halt-thread (current-thread) c))
    ;
    (thread-resume
     (make-thread 
      (lambda ()
	(handler-bind (<condition> bg-condition-handler)
	  (thunk)))
      "bg"))))

(define-syntax (bg . body)
  (run-in-bg
   (lambda ()
     (begin . body))
   (mquote body)))
