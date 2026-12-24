#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  sets
 |
 | Purpose:          Dylan set functions
 `------------------------------------------------------------------------|#

(define-method value-sequence ((self <list>))
  self)

(define-method value-sequence ((self <vector>))
  (vector->list self))

