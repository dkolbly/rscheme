;;
;;  test allocation primitives
;;

;; Name this with "my:" prefix to avoid redefinition warning.
(define (my:port->string port)
  (let ((s (open-output-string)))
    (let loop ()
      (let ((l (read-line port)))
	(if (eof-object? l)
	    (close-output-port s)
	    (begin
	      (write-string s l)
	      (newline s)
	      (loop)))))))

(define (output-from script args)
  (let ((p (open-input-process (format #f "rs -script ~a ~j" script args))))
    (let ((s (my:port->string p)))
      (close-input-port p)
      s)))

(test-section
 (script-environment)
 ;;
 (check "Hello\n[foo]\n[bar]\n"
	(output-from (string-append $srcdir "/d193.script") '("foo" "bar"))))
