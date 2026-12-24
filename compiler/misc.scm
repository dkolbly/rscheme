#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  (rsc)
 |
 `------------------------------------------------------------------------|#

;; TODO: Some of this can go to utils.scm, and move the rest elsewhere.

(define (object->string o)
  (call-with-output-string
   (lambda (p)
     (write o p))))

(define-fluid *source-dir*)
(define-fluid *strategy*)
(define-fluid *code-descriptors*)

(define (mkdir p)
  (close-output-port (open-output-process (string-append "mkdir " p))))

(define (path=? a b)
  (string=? (pathname->string a) (pathname->string b)))

(define (ic-const? ic)
  (instance? ic <ic-const>))

(define (c-text? x)
  (instance? x <curly-braced>))

(define (c-text->string (x <curly-braced>))
  (text x))
