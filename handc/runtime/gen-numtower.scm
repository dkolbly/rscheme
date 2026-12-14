#|------------------------------------------------------------*-Scheme-*--|
 | File:    %p%
 |
 |          Copyright (C)1997, 2026 Donovan Kolbly <d.kolbly@rscheme.org>
 |          as part of the RScheme project, licensed for free use.
 |          See <http://www.rscheme.org/> for the latest information.
 |
 | File version:     %I%
 | File mod date:    %E% %U%
 | System build:     %b%
 | Owned by module:  corelib
 |
 | Purpose:          Generate numtower.ci
 `------------------------------------------------------------------------|#

,(use iolib)

(define output-port (current-output-port))

(define (replace-str text key replacement)
  (string-join replacement (string-split text key)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define arith-template "
obj basic_@name@( obj x, obj y )
{
  if (FIXNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <fixnum> )
       *  using: int_@name@( <raw-int>, <raw-int> )
       */
      CALC(INT_WORD, fx2rawint, fx2rawint, int_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <double-float> )
       *  using: fl_@name@( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, fx2rawint, extract_float, fl_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <long-int> )
       *  using: long_@name@( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, fx2int64, extract_int_64, long_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, fx_to_bignum, noconv, bignum_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <rational> )
       *  using: rational_@name@( <rational>, <rational> )
       */
      CALC(obj, fx_to_rational, noconv, rational_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <complex> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (LONGFLOAT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <fixnum> )
       *  using: fl_@name@( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, fx2rawint, fl_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <double-float> )
       *  using: fl_@name@( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, extract_float, fl_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <long-int> )
       *  using: fl_@name@( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, longint_to_float, fl_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <bignum> )
       *  using: fl_@name@( <double-float>, <double-float> )
       */
      CALC(IEEE_64, extract_float, bignum_to_raw_float, fl_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <rational> )
       *  using: fl_@name@( <double-float>, <double-float> )
       */
      CALC(IEEE_64, extract_float, rational_to_raw_float, fl_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <complex> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (LONG_INT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <fixnum> )
       *  using: long_@name@( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, extract_int_64, fx2int64, long_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <double-float> )
       *  using: fl_@name@( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, longint_to_float, extract_float, fl_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <long-int> )
       *  using: long_@name@( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, extract_int_64, extract_int_64, long_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, longint_to_bignum, noconv, bignum_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <rational> )
       *  using: rational_@name@( <rational>, <rational> )
       */
      CALC(obj, longint_to_rational, noconv, rational_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <complex> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (BIGNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <fixnum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, fx_to_bignum, bignum_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <double-float> )
       *  using: fl_@name@( <double-float>, <double-float> )
       */
      CALC(IEEE_64, bignum_to_raw_float, extract_float, fl_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <long-int> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, longint_to_bignum, bignum_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, noconv, bignum_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <rational> )
       *  using: rational_@name@( <rational>, <rational> )
       */
      CALC(obj, bignum_to_rational, noconv, rational_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <complex> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (RATIONAL_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <fixnum> )
       *  using: rational_@name@( <rational>, <rational> )
       */
      CALC(obj, noconv, fx_to_rational, rational_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <double-float> )
       *  using: fl_@name@( <double-float>, <double-float> )
       */
      CALC(IEEE_64, rational_to_raw_float, extract_float, fl_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <long-int> )
       *  using: rational_@name@( <rational>, <rational> )
       */
      CALC(obj, noconv, longint_to_rational, rational_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <bignum> )
       *  using: rational_@name@( <rational>, <rational> )
       */
      CALC(obj, noconv, bignum_to_rational, rational_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <rational> )
       *  using: rational_@name@( <rational>, <rational> )
       */
      CALC(obj, noconv, noconv, rational_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <complex> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (COMPLEX_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <complex>, <fixnum> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <complex>, <double-float> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <complex>, <long-int> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <complex>, <bignum> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <complex>, <rational> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_@name@( <complex>, <complex> )
       *  using: complex_@name@( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, extract_complex, complex_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else
  {
    scheme_error( \"obj basic_@name@: argument ~s not basic\",
                  1, x );
    return ZERO;
  }
}
")

(define (emit-arith-op name)
  (let ((str (replace-str arith-template "@name@" name)))
    (display str output-port)
    (newline output-port)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define div-template "
obj basic_div( obj x, obj y )
{
  if (FIXNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_div( <fixnum>, <fixnum> )
       *  using: rational_div( <rational>, <rational> )
       */
       CALC(obj, fx_to_rational, fx_to_rational, rational_div, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_div( <fixnum>, <double-float> )
       *  using: fl_div( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, fx2rawint, extract_float, fl_div, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_div( <fixnum>, <long-int> )
       *  using: long_div( <raw-int-64>, <raw-int-64> )
       */
       CALC(obj, fx_to_rational, longint_to_rational, rational_div, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_div( <fixnum>, <bignum> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, fx_to_rational, bignum_to_rational, rational_div, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_div( <fixnum>, <rational> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, fx_to_rational, noconv, rational_div, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_div( <fixnum>, <complex> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_div, noconv);
    }
    else
    {
      scheme_error( \"obj basic_div: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (LONGFLOAT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_div( <double-float>, <fixnum> )
       *  using: fl_div( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, fx2rawint, fl_div, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_div( <double-float>, <double-float> )
       *  using: fl_div( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, extract_float, fl_div, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_div( <double-float>, <long-int> )
       *  using: fl_div( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, longint_to_float, fl_div, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_div( <double-float>, <bignum> )
       *  using: fl_div( <double-float>, <double-float> )
       */
      CALC(IEEE_64, extract_float, bignum_to_raw_float, fl_div, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_div( <double-float>, <rational> )
       *  using: fl_div( <double-float>, <double-float> )
       */
      CALC(IEEE_64, extract_float, rational_to_raw_float, fl_div, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_div( <double-float>, <complex> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_div, noconv);
    }
    else
    {
      scheme_error( \"obj basic_div: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (LONG_INT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_div( <long-int>, <fixnum> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, longint_to_rational, fx_to_rational, rational_div, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_div( <long-int>, <double-float> )
       *  using: fl_div( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, longint_to_float, extract_float, fl_div, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_div( <long-int>, <long-int> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, longint_to_rational, longint_to_rational, rational_div, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_div( <long-int>, <bignum> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, longint_to_rational, bignum_to_rational, rational_div, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_div( <long-int>, <rational> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, longint_to_rational, noconv, rational_div, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_div( <long-int>, <complex> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_div, noconv);
    }
    else
    {
      scheme_error( \"obj basic_div: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (BIGNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_div( <bignum>, <fixnum> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, bignum_to_rational, fx_to_rational, rational_div, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_div( <bignum>, <double-float> )
       *  using: fl_div( <double-float>, <double-float> )
       */
      CALC(IEEE_64, bignum_to_raw_float, extract_float, fl_div, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_div( <bignum>, <long-int> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, bignum_to_rational, longint_to_rational, rational_div, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_div( <bignum>, <bignum> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, bignum_to_rational,  bignum_to_rational, rational_div, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_div( <bignum>, <rational> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, bignum_to_rational, noconv, rational_div, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_div( <bignum>, <complex> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_div, noconv);
    }
    else
    {
      scheme_error( \"obj basic_div: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (RATIONAL_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_div( <rational>, <fixnum> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, noconv,  fx_to_rational, rational_div, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_div( <rational>, <double-float> )
       *  using: fl_div( <double-float>, <double-float> )
       */
      CALC(IEEE_64, rational_to_raw_float, extract_float, fl_div, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_div( <rational>, <long-int> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, noconv, longint_to_rational, rational_div, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_div( <rational>, <bignum> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, noconv, bignum_to_rational, rational_div, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_div( <rational>, <rational> )
       *  using: rational_div( <rational>, <rational> )
       */
      CALC(obj, noconv, noconv, rational_div, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_div( <rational>, <complex> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_div, noconv);
    }
    else
    {
      scheme_error( \"obj basic_div: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (COMPLEX_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_div( <complex>, <fixnum> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_div, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_div( <complex>, <double-float> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_div, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_div( <complex>, <long-int> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_div, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_div( <complex>, <bignum> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_div, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_div( <complex>, <rational> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_div, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: obj basic_div( <complex>, <complex> )
       *  using: complex_div( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, extract_complex, complex_div, noconv);
    }
    else
    {
      scheme_error( \"obj basic_div: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else
  {
    scheme_error( \"obj basic_div: argument ~s not basic\",
                  1, x );
    return ZERO;
  }
}
")

(define (emit-div-op)
  (display div-template output-port)
  (newline output-port))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define compare-template "
int basic_cmp( obj x, obj y )
{
  if (FIXNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <fixnum>, <fixnum> )
       *  using: int_cmp( <raw-int>, <raw-int> )
       */
      CALC(INT_WORD, fx2rawint, fx2rawint, int_cmp, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: int basic_cmp( <fixnum>, <double-float> )
       *  using: fl_cmp( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, fx2rawint, extract_float, fl_cmp, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: int basic_cmp( <fixnum>, <long-int> )
       *  using: long_cmp( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, fx2int64, extract_int_64, long_cmp, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <fixnum>, <bignum> )
       *  using: bignum_cmp( <bignum>, <bignum> )
       */
      CALC(obj, fx_to_bignum, noconv, bignum_cmp, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: int basic_cmp( <fixnum>, <rational> )
       *  using: rational_cmp( <rational>, <rational> )
       */
      CALC(obj, fx_to_rational, noconv, rational_cmp, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: int basic_cmp( <fixnum>, <complex> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_cmp, noconv);
    }
    else
    {
      scheme_error( \"int basic_cmp: argument ~s not basic\",
                    1, y );
      return 0;
    }
  }
  else if (LONGFLOAT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <double-float>, <fixnum> )
       *  using: fl_cmp( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, fx2rawint, fl_cmp, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: int basic_cmp( <double-float>, <double-float> )
       *  using: fl_cmp( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, extract_float, fl_cmp, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: int basic_cmp( <double-float>, <long-int> )
       *  using: fl_cmp( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, extract_float, longint_to_float, fl_cmp, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <double-float>, <bignum> )
       *  using: bignum_cmp( <bignum>, <bignum> )
       */
      CALC(IEEE_64, extract_float, bignum_to_raw_float, fl_cmp, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: int basic_cmp( <double-float>, <rational> )
       *  using: rational_cmp( <rational>, <rational> )
       */
      CALC(IEEE_64, extract_float, rational_to_raw_float, fl_cmp, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: int basic_cmp( <double-float>, <complex> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_cmp, noconv);
    }
    else
    {
      scheme_error( \"int basic_cmp: argument ~s not basic\",
                    1, y );
      return 0;
    }
  }
  else if (LONG_INT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <long-int>, <fixnum> )
       *  using: long_cmp( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, extract_int_64, fx2int64, long_cmp, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: int basic_cmp( <long-int>, <double-float> )
       *  using: fl_cmp( <raw-float>, <raw-float> )
       */
      CALC(IEEE_64, longint_to_float, extract_float, fl_cmp, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: int basic_cmp( <long-int>, <long-int> )
       *  using: long_cmp( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, extract_int_64, extract_int_64, long_cmp, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <long-int>, <bignum> )
       *  using: bignum_cmp( <bignum>, <bignum> )
       */
      CALC(obj, longint_to_bignum, noconv, bignum_cmp, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: int basic_cmp( <long-int>, <rational> )
       *  using: rational_cmp( <rational>, <rational> )
       */
      CALC(obj, longint_to_rational, noconv, rational_cmp, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: int basic_cmp( <long-int>, <complex> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_cmp, noconv);
    }
    else
    {
      scheme_error( \"int basic_cmp: argument ~s not basic\",
                    1, y );
      return 0;
    }
  }
  else if (BIGNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <bignum>, <fixnum> )
       *  using: bignum_cmp( <bignum>, <bignum> )
       */
      CALC(obj, noconv, fx_to_bignum, bignum_cmp, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: int basic_cmp( <bignum>, <double-float> )
       *  using: bignum_cmp( <bignum>, <bignum> )
       */
      CALC(obj, noconv, noconv, bignum_cmp, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: int basic_cmp( <bignum>, <long-int> )
       *  using: bignum_cmp( <bignum>, <bignum> )
       */
      CALC(obj, noconv, longint_to_bignum, bignum_cmp, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <bignum>, <bignum> )
       *  using: bignum_cmp( <bignum>, <bignum> )
       */
      CALC(obj, noconv, noconv, bignum_cmp, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: int basic_cmp( <bignum>, <rational> )
       *  using: rational_cmp( <rational>, <rational> )
       */
      CALC(obj, bignum_to_rational, noconv, rational_cmp, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: int basic_cmp( <bignum>, <complex> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_cmp, noconv);
    }
    else
    {
      scheme_error( \"int basic_cmp: argument ~s not basic\",
                    1, y );
      return 0;
    }
  }
  else if (RATIONAL_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <rational>, <fixnum> )
       *  using: rational_cmp( <rational>, <rational> )
       */
      CALC(obj, noconv, fx_to_rational, rational_cmp, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: int basic_cmp( <rational>, <double-float> )
       *  using: fl_cmp( <double-float>, <double-float> )
       */
      CALC(IEEE_64, rational_to_raw_float, extract_float, fl_cmp, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: int basic_cmp( <rational>, <long-int> )
       *  using: rational_cmp( <rational>, <rational> )
       */
      CALC(obj, noconv, longint_to_rational, rational_cmp, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <rational>, <bignum> )
       *  using: rational_cmp( <rational>, <rational> )
       */
      CALC(obj, noconv, bignum_to_rational, rational_cmp, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: int basic_cmp( <rational>, <rational> )
       *  using: rational_cmp( <rational>, <rational> )
       */
      CALC(obj, noconv, noconv, rational_cmp, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: int basic_cmp( <rational>, <complex> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, real_to_complex, extract_complex, complex_cmp, noconv);
    }
    else
    {
      scheme_error( \"int basic_cmp: argument ~s not basic\",
                    1, y );
      return 0;
    }
  }
  else if (COMPLEX_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <complex>, <fixnum> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_cmp, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: int basic_cmp( <complex>, <double-float> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_cmp, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: int basic_cmp( <complex>, <long-int> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_cmp, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: int basic_cmp( <complex>, <bignum> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_cmp, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: int basic_cmp( <complex>, <rational> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, real_to_complex, complex_cmp, noconv);
    }
    else if (COMPLEX_P(y))
    {
      /*  trying to do: int basic_cmp( <complex>, <complex> )
       *  using: complex_cmp( <raw-complex>, <raw-complex> )
       */
      CALC(cmplx, extract_complex, extract_complex, complex_cmp, noconv);
    }
    else
    {
      scheme_error( \"int basic_cmp: argument ~s not basic\",
                    1, y );
      return 0;
    }
  }
  else
  {
    scheme_error( \"int basic_cmp: argument ~s not basic\",
                  1, x );
    return 0;
  }
}
")

(define (emit-compare-op)
  (display compare-template output-port)
  (newline output-port))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define division-template "
obj basic_@name@( obj x, obj y )
{
  if (FIXNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <fixnum> )
       *  using: rawint_@name@( <raw-int>, <raw-int> )
       */
       CALC(INT_WORD, fx2rawint, fx2rawint, rawint_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <double-float> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, fx_to_bignum, float_to_bignum, bignum_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <long-int> )
       *  using: long_@name@( <raw-int-64>, <raw-int-64> )
       */
       CALC(INT_64, fx2int64, extract_int_64, long_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, fx_to_bignum, noconv, bignum_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <fixnum>, <rational> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> )) ... inexact
       */
      CALC(obj, fx_to_bignum, rational_to_bignum, bignum_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      scheme_error( \"obj basic_@name@: argument ~s is complex\",
                    1, y );
      return ZERO;
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (LONGFLOAT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <fixnum> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> )) ... inexact
       */
      CALC(obj, float_to_bignum, fx_to_bignum, bignum_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <double-float> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> )) ... inexact
       */
      CALC(obj, float_to_bignum, float_to_bignum, bignum_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <long-int> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> )) ... inexact
       */
      CALC(obj, float_to_bignum, longint_to_bignum, bignum_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <bignum> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> )) ... inexact
       */
      CALC(obj, float_to_bignum, noconv, bignum_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <double-float>, <rational> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> )) ... inexact
       */
      CALC(obj, float_to_bignum, rational_to_bignum, bignum_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      scheme_error( \"obj basic_@name@: argument ~s is complex\",
                    1, y );
      return ZERO;
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (LONG_INT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <fixnum> )
       *  using: long_@name@( <long-int>, <long-int> )
       */
      CALC(INT_64, extract_int_64, fx2int64, long_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <double-float> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, longint_to_bignum, float_to_bignum, bignum_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <long-int> )
       *  using: long_@name@( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, extract_int_64, extract_int_64, long_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, longint_to_bignum, noconv, bignum_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <long-int>, <rational> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, longint_to_bignum, rational_to_bignum, bignum_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      scheme_error( \"obj basic_@name@: argument ~s is complex\",
                    1, y );
      return ZERO;
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (BIGNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <fixnum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, fx_to_bignum, bignum_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <double-float> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, noconv, float_to_bignum, bignum_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <long-int> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, longint_to_bignum, bignum_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, noconv, bignum_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <bignum>, <rational> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, noconv, rational_to_bignum, bignum_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      scheme_error( \"obj basic_@name@: argument ~s is complex\",
                    1, y );
      return ZERO;
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (RATIONAL_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <fixnum> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, rational_to_bignum, fx_to_bignum, bignum_@name@, noconv);
    }
    else if (LONGFLOAT_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <double-float> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, rational_to_bignum, float_to_bignum, bignum_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <long-int> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, rational_to_bignum, longint_to_bignum, bignum_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <bignum> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, rational_to_bignum, noconv, bignum_@name@, noconv);
    }
    else if (RATIONAL_P(y))
    {
      /*  trying to do: obj basic_@name@( <rational>, <rational> )
       *  using: bignum_to_float(bignum_@name@( <bignum>, <bignum> ))
       */
      CALC(obj, rational_to_bignum, rational_to_bignum, bignum_@name@, noconv);
    }
    else if (COMPLEX_P(y))
    {
      scheme_error( \"obj basic_@name@: argument ~s is complex\",
                    1, y );
      return ZERO;
    }
    else
    {
      scheme_error( \"obj basic_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (COMPLEX_P(x))
    {
      scheme_error( \"obj basic_@name@: argument ~s is complex\",
                    1, y );
      return ZERO;
    }
  else
  {
    scheme_error( \"obj basic_@name@: argument ~s not basic\",
                  1, x );
    return ZERO;
  }
}
")

(define (emit-division-op name)
  (let ((str (replace-str division-template "@name@" name)))
    (display str output-port)
    (newline output-port)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define logical-template "
obj basic_bitwise_@name@( obj x, obj y )
{
  if (FIXNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      return FX_@NAME@(x, y);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_bitwise_@name@( <fixnum>, <long-int> )
       *  using: long_@name@( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, fx2int64, extract_int_64, long_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_bitwise_@name@( <fixnum>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, fx_to_bignum, noconv, bignum_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_bitwise_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (LONG_INT_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_bitwise_@name@( <long-int>, <fixnum> )
       *  using: long_@name@( <long-int>, <long-int> )
       */
      CALC(INT_64, extract_int_64, fx2int64, long_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_bitwise_@name@( <long-int>, <long-int> )
       *  using: long_@name@( <raw-int-64>, <raw-int-64> )
       */
      CALC(INT_64, extract_int_64, extract_int_64, long_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_bitwise_@name@( <long-int>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, longint_to_bignum, noconv, bignum_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_bitwise_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else if (BIGNUM_P(x))
  {
    if (FIXNUM_P(y))
    {
      /*  trying to do: obj basic_bitwise_@name@( <bignum>, <fixnum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, fx_to_bignum, bignum_@name@, noconv);
    }
    else if (LONG_INT_P(y))
    {
      /*  trying to do: obj basic_bitwise_@name@( <bignum>, <long-int> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, longint_to_bignum, bignum_@name@, noconv);
    }
    else if (BIGNUM_P(y))
    {
      /*  trying to do: obj basic_bitwise_@name@( <bignum>, <bignum> )
       *  using: bignum_@name@( <bignum>, <bignum> )
       */
      CALC(obj, noconv, noconv, bignum_@name@, noconv);
    }
    else
    {
      scheme_error( \"obj basic_bitwise_@name@: argument ~s not basic\",
                    1, y );
      return ZERO;
    }
  }
  else
  {
    scheme_error( \"obj basic_bitwise_@name@: argument ~s not basic\",
                  1, x );
    return ZERO;
  }
}
")

(define (emit-logical-op NAME name)
  (let* ((str1 (replace-str logical-template "@NAME@" NAME))
         (str2 (replace-str str1 "@name@" name)))
    (display str2 output-port)
    (newline output-port)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define not-template "
obj basic_bitwise_not( obj x )
{
  if (FIXNUM_P(x))
  {
    return FX_NOT(x);
  }
  else if (LONG_INT_P(x))
  {
    return long_not(extract_int_64(x));
  }
  else if (BIGNUM_P(x))
  {
    return bignum_not(x);
  }
  else
  {
    scheme_error( \"obj basic_not: argument ~s not basic\",
                  1, x );
    return ZERO;
  }
}
")

(define (emit-not-op)
  (display not-template output-port)
  (newline output-port))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define shift-template "
obj basic_@name@( obj x, int y)
{
  if (FIXNUM_P(x))
  {
      return int_@name@(fx2rawint(x), y);
  }
  else if (LONG_INT_P(x))
  {
      return long_@name@(extract_int_64(x), y);
  }
  else if (BIGNUM_P(x))
  {
      return bignum_@bignum_name@(x, y);
  }
  else
  {
    scheme_error( \"obj basic_@name@: argument ~s not basic\",
                  1, x );
    return ZERO;
  }
}
")

(define (emit-shift-op name bignum-name)
  (let* ((str1 (replace-str shift-template "@name@" name))
	 (str2 (replace-str str1 "@bignum_name@" bignum-name)))
    (display str2 output-port)
    (newline output-port)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define (emit-header)
  (display "
/*-----------------------------------------------------------------*-C-*---
 * File:    %p%
 *
 *          Copyright (C)1997, 2026 Donovan Kolbly <d.kolbly@rscheme.org>
 *          as part of the RScheme project, licensed for free use.
 *          See <http://www.rscheme.org/> for the latest information.
 *
 * File version:     %I%
 * File mod date:    %E% %U%
 * System build:     %b%
 *
 * WARNING:
 *   This file was generated using gen-numtower.scm, located in this directory.
 *   To regenerate: rs -script gen-numtower.scm >numtower.ci
 *------------------------------------------------------------------------*/

#define CALC(t, tr1, tr2, func, func2) t x_c = tr1(x); t y_c = tr2(y); return func2(func(x_c, y_c))
#define noconv
" output-port))

(define (emit-trailer)
  (display "
#undef CALC
#undef noconv
" output-port))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(emit-header)

(emit-arith-op "plus")
(emit-arith-op "minus")
(emit-arith-op "mul")
(emit-div-op)

(emit-compare-op)

(emit-division-op "quotient")
(emit-division-op "remainder")
(emit-division-op "modulo")

(emit-logical-op "AND" "and")
(emit-logical-op "OR" "or")
(emit-logical-op "XOR" "xor")

(emit-not-op)

(emit-shift-op "lshr" "shr")
(emit-shift-op "ashr" "shr")
(emit-shift-op "ashl" "shl")
(emit-shift-op "lshl" "shl")

(emit-trailer)
