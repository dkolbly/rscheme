#|------------------------------------------------------------*-Scheme-*--|
 | Purpose: PG95 Connection establishment
 `------------------------------------------------------------------------|#

(define (postgres-connect db . opts)
  (define (opt kwd)
    (if (memq kwd opts)
	(cadr (memq kwd opts))
	""))
  (pg-connect
   (opt 'host:)
   (opt 'port:)
   (opt 'opts:)
   (opt 'tty:)
   db))

(define-pg-glue (pg-connect (host <raw-string>)
				(port <raw-string>)
				(opts <raw-string>)
				(tty <raw-string>)
				(db <raw-string>))
 literals: ((& <pg-connection>)
	    (& <pg-connect-error>))
{
  PGconn *conn;

  conn = PQsetdb( host[0] ? host : NULL, 
		  port[0] ? port : NULL, 
		  opts[0] ? opts : NULL, 
		  tty[0] ? tty : NULL, 
		  db );
  if (conn && PQstatus(conn) != CONNECTION_BAD)
    {
      REG0 = make4( TLREF(0), raw_db, RAW_PTR_TO_OBJ(conn), FALSE_OBJ, ZERO );
    }
  else
    {
      obj descr;

      if (conn)
	{
	  descr = make_string( PQerrorMessage(conn) );
	  PQfinish(conn);
	}
      else
	{
	  descr = make_string( "bummer" );
	}
      raise_error( make3( TLREF(1), NIL_OBJ, raw_db, descr ) );
    }
  RETURN1();
})

