#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  mlink
 |
 | Purpose:          <seq> objects (tail-growing lists)
 `------------------------------------------------------------------------|#

(define-class <seq> (<object>)
  seq-first
  seq-last)

(define-method initialize ((self <seq>))
  (let ((i (cons 0 '())))
    (gvec-set! self 0 i)
    (gvec-set! self 1 i)
    self))

(define (make-seq)
  (make <seq>
	seq-first: #f
	seq-last: #f))

(define (seq-add! (seq <seq>) item)
  (let* ((the-item item)
	 (i (cons the-item '())))
    (set-cdr! (gvec-ref seq 1) i)
    (gvec-set! seq 1 i)
    the-item))

(define (seq->list (seq <seq>))
  (cdr (gvec-ref seq 0)))

(define (seq-empty? (seq <seq>))
  (null? (cdr (gvec-ref seq 0))))

