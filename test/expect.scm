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
 `------------------------------------------------------------------------|#

;; Record all the tests as one of:
(define *failures* '())
(define *unresolved* '())
(define *untested* '())

;; This is a stack of test-section names, allowing test-sections to be nested.
;; Each element in the list is the test-section name, with the initial value
;; being the name of the test script.
(define-fluid *test-place* #f)

;; Results are compared against expected values with this.
(define compare equal?)

(define (with-place place thunk)
  (fluid-let ((*test-place* place))
    (thunk)))

(define (get-failures)
  *failures*)

(define (get-unresolved)
  *unresolved*)

(define (get-untested)
  *untested*)

(define (report-failure in-expr report-conditions-thunk)
  ;; If a failure is detected anywhere in the test-section, record it once.
  (if *test-place*
      (begin
	(set! *failures* (cons *test-place* *failures*))
	(display (make-string 60 #\-))
	(format #t "\nin ~j::\n" *test-place*)
	(set! *test-place* #f)))
  (format #t "FAIL: ~@#*60s\n" in-expr)
  (report-conditions-thunk (current-output-port)))

;; Call this if there's a harness error running the test,
;; meaning that pass/fail can't be determined due to an unexpected error.
;; This is different than "untested": In the latter the test recognized
;; it couldn't be run.

(define (report-unresolved expr-or-test-name)
  (set! *unresolved* (cons *test-place* *unresolved*))
  (format #t "UNRESOLVED: ~@#*60s\n" expr-or-test-name))

;; Call this if a test detects it can't be run, eg, if a needed module
;; is missing.

(define (report-untested expr-or-test-name)
  (set! *untested* (cons *test-place* *untested*))
  (format #t "UNTESTED: ~@#*60s\n" expr-or-test-name))
  
(define (check* expr expected-value actual-value)
  (format #t "checking ~@#*60s\n" expr)
  (if (not (compare expected-value actual-value))
      (report-failure
       (mquote expr)
       (lambda (port)
	 (format port "  expected ~@#*60s\n" expected-value)
	 (format port "       got ~@#*60s\n" actual-value))))
  (values))

(define-syntax (check expected-value expr)
  (check* (mquote expr) expected-value expr))

(define-syntax (compare-using proc . body)
  (fluid-let ((compare proc))
    (begin . body)))

(define-syntax (test-section place . body)
  (fluid-let ((*test-place* (append (or *test-place* '()) (mquote place))))
    (begin . body)))

(define-syntax (expect-to-fail expr)
  (expect-to-fail* (mquote expr) (lambda () expr)))

(define (expect-to-fail* expr thunk)
  (format #t "checking failure of ~@#*60s\n" expr)
  (handler-case
   (let ((result (thunk)))
     (report-failure
      expr
      (lambda (port)
	(format port "  expected an exception to be raised,\n")
	(format port "  got ~@#*60s\n" result))))
   ((<condition>)
    #t))
  (values))

;; This later gets set to a function to early-exit the test.
(define early-exit-test #f)

(define (load-file file envt)
  (call-with-current-continuation
   (lambda (exit)
     (set! early-exit-test exit)
     (load-file* file envt))))

(define (load-file* file envt)    
  (with-place
   (list file 'file)
   (lambda ()
     (handler-case
      (load-into envt file)
      ((<condition> condition: c)
       (format (current-error-port)
	       "ERROR loading ~a\n~a" file c)
       (report-unresolved (list file 'file)))))))
