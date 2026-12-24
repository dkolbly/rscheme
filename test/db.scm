(if (and (module-loaded? 'db)
	 (module-loaded? 'tables))
    (begin
      ,(use db tables)

      (define x (make-db-table "/etc/passwd"
			       type: 'recno
			       flags: #b10000)) ;; read-only
      (define *keys* (key-sequence x)))
    (report-untested 'make-db-table))
