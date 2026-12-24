#|------------------------------------------------------------*-Scheme-*--|
 | Purpose: Module definition for SHA-256 hash algorithm (rs.net.sha256)
 |
 `------------------------------------------------------------------------|#

(define-module rs.net.sha256 ()
  (&module (import usual-inlines))
  (&module
   (load "digest.scm")
   ;;
   (export sha256-binary-digest 
           sha256-digest)))
