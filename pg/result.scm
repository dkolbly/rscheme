#|------------------------------------------------------------*-Scheme-*--|
 | Purpose: PG95 Result C-object processing (for inside a `pg-with-tuples')
 `------------------------------------------------------------------------|#


(define-pg-glue (pg-field-names (result <pg-result>)
				    (first_index <raw-int>)
				    (index_limit <raw-int>))
{
  int i;
  obj r = NIL_OBJ;

  for (i=index_limit; i>first_index;)
    {
      i--;
      r = cons( make_string( PQfname( result, i ) ), r );
    }
  REG0 = r;
  RETURN1();
})

(define-pg-glue (pg-field-number (result <pg-result>) 
				     (name <raw-string>))
{
  int n = PQfnumber( result, name );
  if (n < 0)
    scheme_error( "rs.db.pg: field ~s not in result", 1, raw_name );
  REG0 = rawint2fx(n);
  RETURN1();
})

(define-pg-glue (pg-field-type (result <pg-result>)
				   (field_num <raw-int>))
{
  REG0 = rawint2fx( PQftype( result, field_num ) );
  RETURN1();
})

(define-pg-glue (pg-field-size (result <pg-result>)
				   (field_num <raw-int>))
{
  int size = PQfsize( result, field_num );
  REG0 = (size < 0) ? FALSE_OBJ : rawint2fx(size);
  RETURN1();
})

(define-pg-glue (pg-get-value (result <pg-result>)
				  (tuple_num <raw-int>)
				  (field_num <raw-int>))
{
  int len;
  obj str;

  if (PQgetisnull( result, tuple_num, field_num ))
    {
      REG0 = FALSE_OBJ;
    }
  else
    {
      len = PQgetlength( result, tuple_num, field_num );
      str = bvec_alloc( len+1, string_class );
      memcpy( PTR_TO_DATAPTR(str), 
    	      PQgetvalue( result, tuple_num, field_num ),
              len );
      REG0 = str;
    }
  RETURN1();
})
