#|------------------------------------------------------------*-Scheme-*--|
 | Purpose: Allow "here" strings a la the shell to be scanned, e.g.,
 |
 |          #"xxx
 |          this is some line
 |          this is another line
 |          #"xxx ; this is the end
 |
 `------------------------------------------------------------------------|#

(define-module rs.io.here-strings (&module)
  (&module
   (import usual-inlines)
   (load "phs.scm")))
