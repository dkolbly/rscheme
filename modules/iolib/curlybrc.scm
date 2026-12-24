#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  iolib
 |
 | Purpose:          object support for curly-brace text {...}
 `------------------------------------------------------------------------|#

;;

(define-class <curly-braced> (<object>)
  (text type: <string>)
  (line-number init-value: #f)
  (input-port-name init-value: #f))

;;

(define-method write-object ((self <curly-braced>) port)
  (output-port-write-char port #\{)
  (write-string port (text self))
  (output-port-write-char port #\}))

(define-method display-object ((self <curly-braced>) port)
  (write-string port (text self)))

(define (string->c-text str)
  (make <curly-braced>
	text: str))
