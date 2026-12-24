#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  objsys
 |
 | Purpose:          methods on <object>
 `------------------------------------------------------------------------|#

;;
;;
;;  methods implemented by <object>
;;

(define-method equal? ((thing1 <object>) (thing2 <object>))
  (eq? thing1 thing2))

(define-method eqv? ((thing1 <object>) (thing2 <object>))
  (eq? thing1 thing2))


(define-class <excess-initializers> (<condition>)
  object
  excess)

(define-method initialize ((self <object>) #rest extra)
  (if (null? extra)
      ;; do nothing
      ;; (it is no longer required, btw, that initialize return self)
      self
      ;; signal an error
      (signal (make <excess-initializers>
		    object: self
		    excess: extra))))

(define-method finalize ((self <object>))
  ;; do nothing
  )
