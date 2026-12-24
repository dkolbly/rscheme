#|------------------------------------------------------------*-Scheme-*--|
 | Purpose:          `path=?' implementation
 `------------------------------------------------------------------------|#

;; rather crude for now...
;;
;; fails sometimes, too
;;
;;  e.g.,
;;     (equal? (string->file "$resource/../foo.data")
;;             (string->file "$install/foo.data"))     ==> #f
;;

(define-method equal? ((x <file-name>) (y <file-name>))
    (string=? (pathname->os-path x) (pathname->os-path y)))

(define-method equal? ((x <directory-name>) (y <directory-name>))
    (string=? (pathname->os-path x) (pathname->os-path y)))

