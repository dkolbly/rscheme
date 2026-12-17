;;;@title Mathematics Test Suite #1
;;;@tag math-1

(define small 1000000)
(define medium 10000000000)
(define big 1000000000000000000000000000000000000000)

(test-section
 (floor ceiling truncate round)

 ;; straight out of R5RS

 (test-section
  (real)
  (check -5.0 (floor -4.3))
  (check -4.0 (ceiling -4.3))
  (check -4.0 (truncate -4.3))
  (check -4.0 (round -4.3))

  (check 3.0 (floor 3.5))
  (check 4.0 (ceiling 3.5))
  (check 3.0 (truncate 3.5))
  (check 4.0 (round 3.5))

  (check #t (inexact? (floor 3.5)))
  (check #t (inexact? (ceiling 3.5)))
  (check #t (inexact? (truncate 3.5)))
  (check #t (inexact? (round 3.5))))

 (test-section
  (rational)
  (let ((x (string->rational "7/2")))
    (if x
	(begin
	  (check 4 (round x))
	  (check #t (exact? (round x))))
	(report-untested 'rational))))

 ;; extensions for medium (longint) and big (bignum) numbers
 (test-section
  (longint bignum)

  (if #f ;; numsimpl.ci doesn't support long ints
      (begin
	(check 333333333333 (truncate (/ medium 3)))
	(check -333333333333 (truncate (/ medium -3))))
      (report-untested '(longint)))

  (if (memq 'full-numeric-tower (os-type))
      (begin
	(check 333333333333333333333333333333333333333 (truncate (/ big 3)))
	(check -333333333333333333333333333333333333333 (truncate (/ big -3))))
      (report-untested '(bignum)))))
