#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  compiler
 |
 | Purpose:          Implement local module scopes
 `------------------------------------------------------------------------|#

(define-class <with-envt> (<scope-record>)
  table
  lexical-enclosing
  dynamic-enclosing)

(define-method lookup ((self <with-envt>) (name <symbol>))
  (or (table-lookup (table self) name)
      (lookup (lexical-enclosing self) name)))

(define (compile/with-module sf form lxe dye mode)
  (let ((e (make <with-envt>
                 table: (module-exports (get-module (cadr form)))
                 lexical-enclosing: lxe
                 dynamic-enclosing: dye)))
    (compile/body (cddr form) e e mode)))
