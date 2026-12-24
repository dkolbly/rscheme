#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  tables
 |
 | Purpose:          symbol-table (ie, hash table with symbol keys) implementation
 `------------------------------------------------------------------------|#

(define-class <symbol-table> (<hash-table>))

(define-method table-key-present? ((self <symbol-table>) (key <symbol>))
  (object-table-probe? self (symbol->hash key) key))

(define-method table-lookup ((self <symbol-table>) (key <symbol>))
  (object-table-lookup self (symbol->hash key) key))

(define-method table-remove! ((self <symbol-table>) (key <symbol>))
  (object-table-remove! self (symbol->hash key) key))

(define-method table-insert! ((self <symbol-table>) (key <symbol>) value)
  (object-table-insert! self (symbol->hash key) key value))

;; introspection

(define-method table-hash-function ((self <symbol-table>))
  symbol->hash)
    
(define-method table-equal-function ((self <symbol-table>))
  eq?)
