#|------------------------------------------------------------*-Scheme-*--|
 |          Copyright (C) 2003 Joerg F. Wittenberger <joerg.wittenberger@pobox.com>
 |          as part of the RScheme project, licensed for free use.
 |          See <http://www.rscheme.org/> for the latest information.
 |
 | Owned by module:  srfi-18
 |
 | Purpose:          Implement thread primitives according to srfi-18.
 `------------------------------------------------------------------------|#

(define thread-start! thread-resume)

(define thread-join! thread-join)

(define thread-suspend! thread-suspend)

(define (thread-terminate! thread)
  (thread-suspend! thread)
  (set-thread-stack!
   thread
   (%make <partial-continuation>
	  (lambda () #f)
	  thread-entry
	  (code-pointer thread-entry)
	  #f))
  (thread-resume thread))
