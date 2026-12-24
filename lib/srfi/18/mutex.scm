#|------------------------------------------------------------*-Scheme-*--|
 |          Copyright (C) 2003 Joerg F. Wittenberger <joerg.wittenberger@pobox.com>
 |          as part of the RScheme project, licensed for free use.
 |          See <http://www.rscheme.org/> for the latest information.
 |
 | Owned by module:  srfi-18
 |
 | Purpose:          Implement mutex.
 `------------------------------------------------------------------------|#

(define (mutex? obj) (instance? obj <semaphore>))

(define (make-mutex . name)
  (make-semaphore (and (pair? name) (car name)) 1))

(define mutex-lock! semaphore-wait)

(define mutex-unlock! semaphore-signal)

(define-syntax (with-mutex mutex . body)
  (mutex-lock! mutex)
  (bind ((#rest r (handler-case
		      (begin . body)
		         ((<condition> condition: c)
			      (mutex-unlock! mutex)
			          (signal c)))))
    (mutex-unlock! mutex)
    (list->values r)))
