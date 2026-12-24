#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  codegen
 |
 | Purpose:          lexical address computation
 `------------------------------------------------------------------------|#

(define (find-lex-addr ct-envt var)
  (let loop ((e ct-envt) (i 0))
    (if (null? e)
	#f ;; a chance [cr 617] it might not be found
	(let ((x (memq var (car e))))
	  (if x
	      (cons i (- (length (car e)) (length x)))
	      (loop (cdr e) (add1 i)))))))
