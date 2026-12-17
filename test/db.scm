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

(if (and (module-loaded? 'db)
	 (module-loaded? 'tables))
    (begin
      ,(use db tables)

      (define x (make-db-table "/etc/passwd"
			       type: 'recno
			       flags: #b10000)) ;; read-only
      (define *keys* (key-sequence x)))
    (report-untested 'make-db-table))
