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

#|
   This file must be loaded from the "test/" directory;
   some test cases rely on it.

   $ cd test
   $ make check [TESTS="test1 test2 ..."]

   The default is "all" which translates to all tests which is computed
   by doing a glob of *.scm in $srcdir and excluding the test support files.

   TODO: Move the support files to a subdir so that a simple glob *.scm will
   find all the tests. This would be useful when tests want to add additional
   .scm files that are part of the test but aren't the test itself.
|#

,(use compiler mlink paths regex repl sort)

;; We rely on (current-within-directory) being $srcdir, which works because
;; loading this file sets this up. We use $srcdir and not
;; current-within-directory in the testsuite to provide a constant value.
(define $srcdir (pathname->os-path (current-within-directory)))

;;; use a feature-id to let suites run without this driver,
;;; and structure the driver as a module
;;;
;;;  each test suite we load will be in a fresh 
;;;  top-level contour that imports `usual-inlines' 
;;;  and `test.driver'

(define-module test.driver ()
  (&module
   (import usual-inlines compiler mlink repl)
   (implements Test-Suite-Driver)
   ;;
   (load "expect.scm")
   ;;
   (export check
	   compare-using
	   early-exit-test
	   expect-to-fail
	   get-failures
	   get-unresolved
	   get-untested
	   load-file
	   module-loaded?
	   report-untested
	   test-section
	   with-place)))

,(use test.driver)

(set! *load-path* (cons (string->dir $srcdir) *load-path*))

(define $section-break (string-append (make-string 70 #\=) "\n"))

(define $subsection-break (string-append (make-string 70 #\-) "\n"))

(define (run-test name)
  (display $section-break)
  (format #t "test file: ~s\n" name)
  (let ((envt (make-top-level-contour)))
    (use-in 'usual-inlines envt)
    (use-in 'test.driver envt)
    (eval `(define $srcdir ,$srcdir) envt)
    (load-file (string-append name ".scm") envt)))

(define match-suite-file
  (reg-expr->proc '(entire (seq (let name (+ (not #\.))) ".scm"))))

(define (find-suite-components)
  (let ((p (open-input-process
	    (string-append "cd " $srcdir " && /bin/ls"))))
    (call-with-list-extending
     (lambda (add)
       (let loop ()
	 (let ((l (read-line p)))
	   (if (eof-object? l)
	       (close-input-port p)
	       (bind ((s e name (match-suite-file l)))
		 (if (and s (not (member name '("run-tests" "expect"))))
		     (add name))
		 (loop)))))))))

;; Call this with a sorted list, removes duplicates.
;; TODO: Move to a more generic location.
(define (uniquify lst)
  (call-with-list-extending
   (lambda (add)
     (let loop ((lst lst))
       (if (not (null? lst))
	   (let ((arg (car lst)))
	     (if (null? (cdr lst))
		 ;; Last element in list, must be unique
		 (add arg)
		 ;; Not last element, ignore if same as next element
		 (begin
		   (if (not (equal? arg (cadr lst)))
		       (add arg))
		   (loop (cdr lst))))))))))

(define (enumerate-tests test-list)
  (let ((tests (call-with-list-extending
		(lambda (add)
		  (let loop ((tests test-list))
		    (if (not (null? tests))
			(let ((arg (car tests)))
			  (if (string=? arg "all")
			      (for-each add (find-suite-components))
			      (add arg))
			  (loop (cdr tests)))))))))
    ;; Remove duplicates
    (uniquify (sort tests string<?))))

;; Return `lst' with all symbols changed to strings.
;; `lst' may only contains symbols and strings.

(define (all-symbols->strings lst)
  (map (lambda (s)
	 (if (string? s) s (symbol->string s)))
       lst))

;; Main entry point. This is invoked by Makefile.
;; Returns #t if all tests pass (not including untested tests).

(define (run-tests test-list)
  ;; Find the tests
  (let ((test-list (enumerate-tests (all-symbols->strings test-list))))
    (format #t "Running tests; ~a\n" test-list)
    ;; Run the selected tests
    (for-each run-test test-list)
    ;; Print the results
    (let ((failures (get-failures))
	  (unresolved (get-unresolved))
	  (untested (get-untested))
	  (report-results (lambda (result-kind-name tests)
			    (display $subsection-break)
			    (format #t "~a:\n" result-kind-name)
			    (for-each (lambda (e)
					(display (reverse e))
					(newline))
				      tests))))
      (newline)
      (display $section-break)
      (format #t "TEST SUMMARY\n")
      (if (and (null? failures) (null? unresolved))
	  (format #t "No failures or unresolved tests\n"))
      (if (not (null? failures))
	  (report-results "FAILURE" failures))
      (if (not (null? unresolved))
	  (report-results "UNRESOLVED" unresolved))
      (if (not (null? untested))
	  (report-results "UNTESTED" untested))
      (display $section-break)

      ;; A non-zero exit code tells the test runner there's a problem.
      (if (and (null? failures) (null? unresolved))
	  (process-exit 0)
	  (process-exit 1)))))
