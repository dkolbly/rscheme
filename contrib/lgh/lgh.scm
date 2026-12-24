,(use repl)

(define *top-level* #f)

(define (eval-string str)
  (eval (with-input-from-string str read) *top-level*))

(define (main args)
  (set! *top-level* (make-user-initial))
  ;; just return the eval-string procedure
  eval-string)

(restart-with "sys.img" main)