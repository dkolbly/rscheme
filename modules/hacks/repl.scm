#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  hacks
 |
 | Purpose:          REPL/Module interaction support
 `------------------------------------------------------------------------|#

(define-generic-function repl)

(define-method env-and-name ((self <symbol>))
  (values (top-level-envt (get-module self)) self))

(define-method env-and-name ((self <top-level-contour>))
  (if (owner self)
      (env-and-name (owner self))
      (values self 'top)))

(define-method env-and-name ((self <module>))
  (let ((n (assq self (map (lambda (p)
			     (cons (cdr p) (car p)))
			   (installed-modules)))))
    (values (top-level-envt self) 
	    (if n (cdr n) 'top))))

;;;

(define (repl-in env n)
  (if (and (= (length n) 1)
	   (symbol? (car n)))
      (repl (car n))
      (format #t "`,~s' is invalid; expected a single module name\n" 
	      (cons 'go n))))

(%early-once-only
 (define-command-proc (in)
   repl-in
   ((",(in n)" "start repl in module named `n'"))))

;;;

(define-method repl ((self <object>))
  (bind ((e n (env-and-name self)))
    (cmd-loop e (format #f "~a[~~d]=>" n))))
