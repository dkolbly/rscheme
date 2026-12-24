#|------------------------------------------------------------*-Scheme-*--|
 | Purpose: safe scheme/C glue with PG95-specific types
 `------------------------------------------------------------------------|#

(define-macro (define-pg-glue args . body)
  `(define-safe-glue ,args
     type-handler: (<pg-connection>
		    (direct-instance? <pg-connection>)
		    ("PGconn *~a"
		     "(PGconn *)OBJ_TO_RAW_PTR(gvec_ref(~a,SLOT(1)))"))
     type-handler: (<pg-result>
		    (class-eq? <pg-result>)
		    ("PGresult *~a"
		     "(PGresult *)OBJ_TO_RAW_PTR(gvec_ref(~a,SLOT(0)))"))
     properties: ((other-h-files "gettuple.h" "<libpq-fe.h>")
		  (other-c-files "gettuple.c")
		  (other-lib-dirs "/usr/local/pgsql/lib")
		  (other-local-include-dirs ".")
		  (other-include-dirs "/usr/local/pgsql/include")
		  (other-libs "pq"))
     ,@body))
