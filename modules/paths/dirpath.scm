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
 | Owned by module:  paths
 |
 | Purpose:          parsing to make <directory-name>'s and utilities
 `------------------------------------------------------------------------|#

;; *current-within-dir* provides a thread-local value for the "current
;; directory" (getpwd in posix parlance). Most file operations use this value
;; for the current directory instead of *process-dir*. Here "." refers to
;; *current-within-dir*.
;; *current-within-dir* used to be named *current-dir*, and its getter was
;; previously named (current-within-directory). Those names are too easily confused
;; with (process-directory). "-within-" is present in the name to call out its
;; special and subtle difference from the process directory.
;;
;; *process-directory* is a low-level concept; where the process's
;; current working directory is, hence the directory to which 
;; the os path "." refers.
;;
;; TODO: The usage is not consistent and needs cleanup. Eg, function naming
;; needs to be more consistent to distinguish *current-within-dir* from
;; *process-directory* related functions. Suggestion: Use the prefix "os-"
;; consistently for all process-directory related functions -> any function
;; without the "os-" prefix uses *current-within-dir*.

;; This is cleared when the process-level wd is changed
;; by chdir.  Hence, it should never be referred to directly,
;; only via (process-directory).

(define *process-dir* #f)
(set! *process-dir* #f)         ; reset to #f when image is reloaded

;; Not thread-safe.

(define (process-directory)
  (if (not *process-dir*)
      (set! *process-dir* (string->dir (os-getwd))))
  *process-dir*)

;; #[<dir> ./]
;; rooted-at=#f means $dot-dir
;; TODO: Create $dot-root -> relative to (process-directory) ?

(%early-once-only
(define $dot-dir (make <directory-name>
		       rooted-at: #f
		       steps: '())))

;; used to be an explicit fluid var, no longer

(define-thread-var *current-dir* $dot-dir)

;; Return the most recent value passed to within-dir or $dot-dir.

(define (current-within-directory)
  *current-dir*)

;; Relative paths are interpreted relative to the current value of
;; *current-dir*.

(define (within-directory (dir <directory-name>) thunk)
  (thread-let ((*current-dir* (append-dirs *current-dir* dir)))
    (thunk)))

;; Return the absolute path of the current directory or signal an error if
;; it is unknown.

(define (current-absolute-within-directory)
  (let ((p (process-directory)))
    (if (rooted-at p)
	(append-dirs p (current-within-directory))
	(error "current-absolute-within-directory: absolute path not known"))))

;; Convert a directory name to a string, leaving special directories alone.

(define-method pathname->string ((p <directory-name>))
  (dir->string p "/" root-name))

;; Convert a directory name to a string, expanding special directories.

(define-method pathname->os-path ((self <directory-name>))
  (dir->string self "" expanded-name))

;; Return directory with special directories expanded.

(define (dir->os-dir (dir <directory-name>))
  (cond ((not (rooted-at dir)) dir)
	((string=? (root-name (rooted-at dir)) "/") dir)
	(else
	 (let ((raw-expanded-root (parse-dname (expanded-name
						(rooted-at dir)))))
	   (if (string=? (car raw-expanded-root) "")
	       (make <directory-name>
		 rooted-at: $system-root
		 steps: (append (cdr raw-expanded-root) (steps dir)))
	       (make <directory-name>
		 rooted-at: #f
		 steps: (append raw-expanded-root (steps dir))))))))

(define (up->dot-dot item)
  (if (eq? item 'up)
      ".."
      item))

(define (dir->string (p <directory-name>) (suffix <string>) root-xlate)
  (let* ((r (rooted-at p))
	 (rx (if r (root-xlate r) "")))
    (if (null? (steps p))
	(if r rx (string-append "." suffix))
	(let ((m (string-join #\/ (map up->dot-dot (steps p)))))
	  (string-append rx m suffix)))))

;; note that "/foo" relative to "../bleen" gives "/foo"
;; (which is what one should expect)

(define (append-dirs p1 p2)
  (if (rooted-at p2)		;; if p2 is rooted, then forget relativity
      p2
      (let loop ((i (append (steps p1) (steps p2))) 
		 (r '()))
	(if (null? i)
	    (make <directory-name> 
		  rooted-at: (rooted-at p1) 
		  steps: (reverse r))
	    (case (car i)
	      ((up) (if (and (pair? r)
			     (not (eq? (car r) 'up)))
			(loop (cdr i) (cdr r))
			(loop (cdr i) (cons 'up r))))
	      (else (loop (cdr i) (cons (car i) r))))))))

(define (string->dir str)
  (steps->dir (parse-dname str)))

;; Convert a directory (represented as a list of strings) to a
;; <directory-name> object.
(define (steps->dir steps)
  (bind ((r s (simplify steps)))
    (if (and (null? s) (not r))
	$dot-dir
	(make <directory-name> 
	      rooted-at: r
	      steps: s))))

;; returns the NAME of the last directory in the given directory
;; or #f if the last directory is not named (ie, it is "..")
;;   for example:
;;	(last-directory (string->dir "/tmp/foo")) => "foo"
;;	(last-directory (string->dir "../bleen/foo")) => "foo"
;;	(last-directory (string->dir "../..")) => #f

(define (last-directory dir)
    (let ((p (steps dir)))
	(if (null? p)
	    #f
	    (let ((l (last p)))
		(if (string? l)
		    l
		    #f)))))


;; eliminate a common prefix of two directories
;;
;;  For example:
;;      d1 = /tmp/foo_dir/
;;      d2 = /tmp/quux_dir/
;;  Compute how to get from d1 to d2
;;  (dir-from-to d1 d2) ==> ../quux_dir/

;;	To get from		To			    Use
;;	-----------		----------------------	    -----------
;;      /tmp/foo_dir		/tmp/foo_dir/blech_dir	==> blech_dir/
;;      /tmp/foo_dir/blech_dir	/tmp/foo_dir		==> ../
;;	../blah/foo/		../blah/quux/		==> ../quux
;;	/tmp/foo_dir		../blah			==> $(WD/..)/blah
;;	./			../foo			==> ../foo
;;	blech_dir/		./			==> ../
;;	blech_dir/yy		foo_dir/xx		==> ../../

(define (dir-from-to d1 d2)
    (if (and (rooted-at d2) (not (rooted-at d1)))
	d2
	(if (and (rooted-at d1) (not (rooted-at d2)))
	    (dir-from-to d1 (append-dirs (current-absolute-within-directory)
					 d2))
	    (if (and (rooted-at d1) 
		     (rooted-at d2) 
		     (not (equal? (car (steps d1)) 
		     	          (car (steps d2)))))
	    	d2
		(let loop ((from (steps d1)) (to (steps d2)))
		    (if (null? from)
			(make <directory-name> 
			      steps: to
			      rooted-at: #f)
			(if (and (pair? to) 
				    (equal? (car from) (car to)))
			    (loop (cdr from) (cdr to))
			    (make <directory-name> 
				  rooted-at: #f
				  steps: (append (map (lambda (x) 
							'up) 
						      from) 
						 to)))))))))
						
;; Return a list of the directories above (and including) the given directory.
;;
;; for example
;;   (dir-parents #[<dir> /tmp/foo/bar/quux/]) =>
;;         (#[<dir> /tmp/]
;;          #[<dir> /tmp/foo/]
;;          #[<dir> /tmp/foo/bar/]
;;          #[<dir> /tmp/foo/quux/])

(define (dir-parents (dir <directory-name>))
  (let loop ((d (reverse (steps dir)))
	     (a '())
	     (r '()))
    (if (null? d)
	r
	(let ((next-a (cons (car d) a)))
	  (loop (cdr d)
		next-a
		(cons (make <directory-name>
			    rooted-at: (rooted-at dir)
			    steps: (reverse d))
		      r))))))

;; Convert a current-within-dir-relative path to a process-directory-relative
;; path, expanding any present <root-dir> directory.

(define-method relative-file ((file <string>))
  (pathname->os-path (append-path (current-within-directory) 
				  (string->file file))))

(define-method relative-file ((file <file-name>))
  (pathname->os-path (append-path (current-within-directory) file)))

(define-method relative-file ((dir <directory-name>))
  (pathname->os-path (append-dirs (current-within-directory) dir)))

;; Remove the common prefix directory from a file name.

(define (file-relative-to-dir (f <file-name>) (dir <directory-name>))
  (make <file-name>
        file-directory: (dir-from-to dir (file-directory f))
        filename: (filename f)
        extension: (extension f)))

