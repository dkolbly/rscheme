#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  tables
 |
 | Purpose:          string (case-sensitive) tables
 `------------------------------------------------------------------------|#

(define-class <string-table> (<hash-table>))

(define-method table-key-present? ((self <string-table>) (key <string>))
  (string-table-probe? self (string->hash key) key))

(define-method table-lookup ((self <string-table>) (key <string>))
  (string-table-lookup self (string->hash key) key))

(define-method table-remove! ((self <string-table>) (key <string>))
  (string-table-remove! self (string->hash key) key))

(define-method table-insert! ((self <string-table>) (key <string>) value)
  (string-table-insert! self (string->hash key) key value))

;; introspection

(define-method table-hash-function ((self <string-table>))
    string->hash)
    
(define-method table-equal-function ((self <string-table>))
    string=?)
