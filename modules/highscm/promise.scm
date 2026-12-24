#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  high-scheme
 |
 | Purpose:          delay and force
 `------------------------------------------------------------------------|#

(define-class <promise> (<object>)
  compute-using
  (computed-value init-value: #f))

(define-method force ((self <object>))
  self)

(define-method force ((self <promise>))
  (let ((thunk (compute-using self)))
    (if thunk
	(begin
	  (set-compute-using! self #f)
	  (set-computed-value! self (thunk))))
    (computed-value self)))

(define-syntax (delay expr)
  (make <promise>
	compute-using: (lambda () expr)))

(define-method write-object ((self <promise>) port)
  (if (compute-using self)
      (format port "#[<promise>]")
      (format port "#[<promise> fulfilled]")))
