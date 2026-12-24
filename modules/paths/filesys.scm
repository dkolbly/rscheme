#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  paths
 |
 | Purpose:          User-level interface to the file system
 |------------------------------------------------------------------------|
 | Notes:
 |      These functions take <*-name> arguments and translate them
 |      for use by the underlying OS
 `------------------------------------------------------------------------|#

(define (file-exists? file)
  (os-file-exists? (relative-file file)))

;; FIXME: Should this call relative-file?
(define (chdir path)
  (os-setwd! path)
  ;; flush the "getwd" cache
  (set! *process-dir* #f)
  path)
