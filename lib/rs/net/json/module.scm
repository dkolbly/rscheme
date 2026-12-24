;;;     A JSON parser and printer for RScheme
;;;

(define-module rs.net.json ()
  (&module
   (import usual-inlines)
   (load "reader.scm")
   (load "writer.scm")
   ;;
   (export read-json
           write-json)))
