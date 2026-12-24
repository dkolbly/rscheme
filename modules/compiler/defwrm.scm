(define-rewriter (define-write-method form)
  (cons 'define-method (cons 'write-object (cdr form))))

(define-thread-var *place* '())
