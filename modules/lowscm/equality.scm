#|------------------------------------------------------------*-Scheme-*--|
 | Purpose:          equality predicates (generic functions)
 `------------------------------------------------------------------------|#

;;
;; these predicates are available...
;;
;; the default behavior (defined in objsys/object.scm) is
;; that of eq?, but they are specialized later (in highscm/equiv?)

(define-generic-function equal?)
(define-generic-function eqv?)
