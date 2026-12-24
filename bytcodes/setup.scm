;;
;; load and process bytecodes
;;
;; Note: This file is unused during normal builds.
;;

(load "process.scm")
(process-defs-file)
(create-primop-module 'primops)

;;
;; install them
;;

(load "loadbyt.scm")
(%save-self "-- bytecodes installed")
