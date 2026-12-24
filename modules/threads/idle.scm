(define (idle)
  (let loop ((i 0))
    ;;
    (if (eq? (cdr *ready-queue*) *ready-queue*)
	(sleep-process-until-thread-awakens)
	(thread-yield))
    (loop (+ i 1))))

