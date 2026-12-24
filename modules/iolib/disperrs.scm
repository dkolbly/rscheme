#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  iolib
 |
 | Purpose:          rendition functions for <condition>'s
 |------------------------------------------------------------------------|
 | Notes:
 |      These rendition functions are for <condition>'s defined
 |      in earlier modules
 `------------------------------------------------------------------------|#

(define-method display-object ((self <excess-initializers>) port)
  (format port "excess initializers supplied to `make' of a ~s\n"
	  (class-name (object-class (object self))))
  (let loop ((x (excess self)))
    (if (pair? x)
	(if (pair? (cdr x))
	    (begin
	      (format port "    ~s ~#*@55s\n" (car x) (cadr x))
	      (loop (cddr x)))
	    (format port "   ~s (value missing)\n" (car x)))
	(values))))
