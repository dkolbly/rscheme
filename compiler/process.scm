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
 | Owned by module:  (rsc)
 |
 `------------------------------------------------------------------------|#

;; --help output
;; N.B. Some of these options are handled by the rsc wrapper shell script.
;; Keep this list in alphabetical order.
;;
;; TODO: More consistency: --foo=bar --> --foo bar
;; TODO: More consistency -foo vs --foo,
;;       except --help -> have both -help and --help
;;       More consistency within Rscheme -> -foo
;;       More consistency with general usage -> -f and --foo

(define $help-text
  "Usage:
  rsc [-abt] [-precore|-corelib|-lowscm] [options] file1.mcf [file2.mcf ...]

Options:
  --help           - Display this help text
  -ccode           - Compile to C code instead of bytecode
  -e expr          - Evaluate `expr'
  -exit            - Halt option processing and exit
  -I <source-dir>  - Add `source-dir' to the source search path
  --makefile=<makefile>
                   - Set the name of the generated makefile
  --module-makefile=<makefile>
                   - Set the makefile fragment included by the
                     generated makefile
  -o <target> [<extra-module1> ...]
                   - Add the extra modules to the current set and write
                     the bootable image to <target>
  -o.noconf <target> [<extra-module1> ...]
                   - Same as `-o' except do not write configuration files
  -p               - Ignored, for backward compatibility
  -P <dir>         - Set the \"dest\" directory, $dest to <dir>, and
                     set the \"image\" directory $image to <dir>/modules
  -pragma <pragma> - Add `pragma' to the list of compiler pragmas
  --repl           - Start a repl, then exit,
                     useful for debugging the compiler
  -rsrc <search-dir>
                   - Add `search-dir' to the resource search path
  --target-dest-dir=<dir>
                   - Set the target dest directory $dest to `dir' 
  --target-image-dir=<dir>
                   - Set the target image directory $image to `dir' 
  -v               - Turn on verbose mode

These special options are handled by the rsc shell script and must appear
in the order presented under \"Usage\":
  -abt             - Turn on apply backtracing
  -precore         - For compiling the precore module
  -corelib         - For compiling the corelib module
  -lowscm          - For compiling the lowscm module
")

;; this is set when we are re-awakened from a saved image

(define random-delta 0)

(define (my-random)
  (bitwise-and (+ (random) random-delta) #x1fffffff))

(define *process-dir* #f)
(define *initial-pragmas* '())

;; Resource search list.
;; The term "path" here is akin to the use of the PATH shell variable.
;;
;; The resource directory itself is not exported to prevent people from trying
;; to use it. Given that there are two "install" directories (the build
;; compiler's and the compiler we're building), it adds to the confusion to
;; have more variables that can have two meanings. This is the build compile's
;; resource search path. It is overriden by $awake to the location where the
;; build compiler's rs is actually invoked from.
;;
;; The initial value will cause a crash on purpose.
;; The correct value is set by $awake.

(define *resource-path* #f)

;; Source search list.
;; This is added to with the "-I" command line arg.
;; This is empty because the *source-dir* is already searched by locate-source.

(define *source-path* '())

;; The name of the generated makefile for compiling the generated C code.
;; The path is relative to the current directory.

(define *makefile-name* #f)

;; TODO: Delete in time.
;;(define *resource-path*
;;  (list (append-dirs *cfg-install-dir* (string->dir "resource"))))

;; These are used to control where output goes,
;; overriding anything specified or inferred from 
;; the module control form.  They are set using
;; --target-dest-dir= and --target-image-dir= command-line
;; options

(define *target-dest-dir* #f)
(define *target-image-dir* #f)

;; The dest special root.
;; For the Rscheme build tree this is $(abs_top_builddir).
;; This special root is only valid in the compiler.
;; The actual path is set by `$awake'.
;; TODO: [source] special root?

(define $dest-root #f) ;; $dest
(%early-once-only
 (set! $dest-root (make <root-dir> 
		    root-name: "$dest/"
		    expanded-name: "./"))
 (add-special-root! "$dest" $dest-root))
(define (set-dest-root! (dir <directory-name>))
  (set-expanded-name! $dest-root (pathname->string dir)))
(define (dest-root-dir) (root-dir->dir $dest-root))

;; The image special root: the directory where the compiler puts images.
;; For the Rscheme build tree this is $dest-root/install/resource/modules.
;; This special root is only valid in the compiler.
;; The actual path is set by `$awake'.

(define $image-root #f) ;; $image
(%early-once-only
 (set! $image-root (make <root-dir> 
		     root-name: "$image/"
		     expanded-name: "./"))
 (add-special-root! "$image" $image-root))
(define (set-image-root! (dir <directory-name>))
  (set-expanded-name! $image-root (pathname->string dir)))
(define (image-root-dir) (root-dir->dir $image-root))

(define ($awake)
  (for-each (lambda (thunk) (thunk))
	    $init-thunks)
  (set! *process-dir* (process-directory))
  (let ((p (open-input-process "date")))
    (set! random-delta (string->hash (read-line p)))
    (close-input-port p))
  (set-dest-root! *cfg-dest-dir*)
  (set-image-root! *cfg-image-dir*)
  (if *building-rscheme*
      ;; Set the resource-search path to our build tree. Currently it points
      ;; to the build compiler's tree.
      (set! *resource-path*
	    (list (append-dirs *cfg-dest-dir*
			       (string->dir "install/resource"))))
      ;; $resource-root is set when we start up by rootpath.scm.
      (set! *resource-path*
	    (list (root-dir->dir $resource-root))))
  (reinit-library-path))

;; this is called when we get arguments
;; (but it is NOT called when we don't get arguments)

(define (process-cmd-line args)
  (if (null? args)
      #t  ;; start a REPL by default
      (process-cmd-line* (car args) (cdr args))))

(define (process-cmd-line* (sw <string>) cdr-args)
  ;; Keep this list in alphabetical order.
  (cond
   ;; -? is kept for backward compatibility
   ((or (string=? sw "--help") (string=? sw "-help") (string=? sw "-?"))
    (display $help-text)
    #f)
   ((string=? sw "-ccode")
    (fluid-let ((*strategy* 'ccode))
      (process-cmd-line cdr-args)))
   ((string=? sw "-e")
    (eval (with-input-from-string (car cdr-args) read) *self*)
    (process-cmd-line (cdr cdr-args)))
   ((string=? sw "-exit")
    #f)
   ((string=? sw "-I")
    (set! *source-path* (cons (string->dir (car cdr-args)) *source-path*))
    (process-cmd-line (cdr cdr-args)))
   ;; TODO: Can we get rid of make-copy-mode? Kept undocumented for now.
   ((string=? sw "-make-recopies")
    (set! *make-copy-mode* #t)
    (process-cmd-line cdr-args))
   ((and (> (string-length sw) 11)
	 (string=? (substring sw 0 11) "--makefile="))
    (set! *makefile-name* (substring sw 11))
    (process-cmd-line cdr-args))
   ((and (> (string-length sw) 18)
	 (string=? (substring sw 0 18) "--module-makefile="))
    (set! *module-makefile-name* (substring sw 18))
    (process-cmd-line cdr-args))
   ((or (string=? sw "-o")
	(string=? sw "-o.noconf"))
    (let ((target (car cdr-args)))
      (if (string=? target "-")
	  (set! target (pathname->string
			(string->file "$install/resource/system.img"))))
      (set! *modules* (append *modules* (map string->symbol (cdr cdr-args))))
      (format #t "building: ~s\n" target)
      (format #t "modules: ~s\n" *modules*)
      (write-bootable-image target)
      ;;
      ;; construct the configuration files
      ;;
      (if (string=? sw "-o")
	  (create-config-files (map get-ct-module *modules*)))
      #f))
   ((string=? sw "-p")
    ;; For backwards compatibility this option is kept, but it does nothing.
    (process-cmd-line cdr-args))
   ;;
   ((string=? sw "-P")
    ;; Set a new dist dir (AKA top build dir).
    (let ((dir (string->dir (car cdr-args))))
      (set-dest-root! dir)
      (set-image-root! (append-dirs dir (string->dir "modules")))
      ;; Our modules/packages can get installed in the new
      ;; $dest-root/modules, which other packages might reference.
      ;; `reinit-library-path' adds "/modules" to `$dest-root'.
      (set! *resource-path*
	    (cons dir *resource-path*))
      (reinit-library-path))
    (process-cmd-line (cdr cdr-args)))
   ;;
   ((string=? sw "-pragma")
    (set! *initial-pragmas* (cons (string->symbol (car cdr-args))
				  *initial-pragmas*))
    (process-cmd-line (cdr cdr-args)))
   ((string=? sw "-repl")
    #t)
   ((string=? sw "-rsrc")
    (set! *resource-path*
	  (cons (string->dir (car cdr-args)) *resource-path*))
    (reinit-library-path)
    (process-cmd-line (cdr cdr-args)))
   ;;
   ((and (> (string-length sw) 18)
         (string=? (substring sw 0 18) "--target-dest-dir="))
    (set! *target-dest-dir* (string->dir (substring sw 18)))
    ;; For backward compatibility, this also adds the directory to
    ;; *source-path*.
    (set! *source-path* (cons *target-dest-dir* *source-path*))
    (process-cmd-line cdr-args))
   ((and (> (string-length sw) 19)
         (string=? (substring sw 0 19) "--target-image-dir="))
    (set! *target-image-dir* (string->dir (substring sw 19)))
    (process-cmd-line cdr-args))
   ((string=? sw "-v")
    (set! *tl-report* #t)
    (process-cmd-line cdr-args))
   (else
    ;; normal compilation...
    (for-each (lambda (a)
		(format #t "processing: ~a\n" a)
		(let ((bcx (mcf-load a)))
		  (if *makefile-name*
		      (set-makefile-name! bcx *makefile-name*))
		  (write-module bcx)))
	      (cons sw cdr-args))
    #f))) ;; return #f to suppress the starting of a REPL

#|
(register-interrupt-handler! 
 6
 (lambda (pid t rc) 
   (format #t "process ~d: ~s ~d\n" pid t rc)))
|#
