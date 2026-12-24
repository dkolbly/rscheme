#|------------------------------------------------------------*-Scheme-*--|
 | Owned by module:  (rsc)
 |
 `------------------------------------------------------------------------|#

#| TODO: This file is no longer used, delete in time.

;; install a hook in the rs-0.6 paths module
;; FIXME: Where is other-special-root defined?

(set! other-special-root
      (lambda (str)
	(if (string=? str "$dist")
	    $dist-root
	    #f)))

|#
