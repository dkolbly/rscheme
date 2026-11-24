#|------------------------------------------------------------*-Scheme-*--|
 | File:    %p%
 |
 |          Copyright (C)1997 Donovan Kolbly <d.kolbly@rscheme.org>
 |          as part of the RScheme project, licensed for free use.
 |          See <http://www.rscheme.org/> for the latest information.
 |
 | File version:     %I%
 | File mod date:    %E% %U%
 | System build:     %b%
 |
 | Purpose:          load the bytecodes into the build compiler
 `------------------------------------------------------------------------|#

;; Note: Same as setup.scm, this file is unused during normal builds.

;; Note: A lot of the code here is unused elsewhere. And it's confusing to
;; have it elsewhere given that this file is normally not used.

(define *dist-resource-path*
  (list (append-dirs (root-dir->dir $dest-root) (string->dir "resource"))
	(append-dirs (root-dir->dir $dest-root) (string->dir "install/resource"))))

(define (locate-resource search-path rsrc-path)
  (let ((f (string->file rsrc-path)))
    (format #t "looking for ~s along ~s\n" rsrc-path search-path)
    (let loop ((i search-path))
      (if (null? i)
	  #f
	  (let ((p (append-path (car i) f)))
	    (format #t "checking: ~s\n" p)
	    (if (file-exists? (pathname->string p))
		p
		(loop (cdr i))))))))

(define (locate-dist-resource rsrc-path)
  (locate-resource *dist-resource-path* rsrc-path))

(load (pathname->string (locate-dist-resource "compiler/bytecode/bcgen.scm")))

(set! $bytecodes
  (with-input-from-file 
      (pathname->string
       (locate-dist-resource "compiler/bytecode/bctable.dat"))
    read))

(format #t "** ~d bytecodes loaded **\n" (length $bytecodes))

(define $primops
  (let ((t (make-table eq? identity)))
    (for-each
     (lambda (ent)
       (table-insert! t 
		      (cdr (assq 'bytecode (vector-ref ent 3)))
		      ent))
     (with-input-from-file
	 (pathname->string 
	  (locate-dist-resource "compiler/bytecode/potable.dat"))
       read))
    t))

(format #t "** ~d primops loaded**\n" (table-size $primops))
