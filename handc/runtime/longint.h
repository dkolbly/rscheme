/*-----------------------------------------------------------------*-C-*---
 * File:    %p%
 *
 *          Copyright (C)1997 Donovan Kolbly <d.kolbly@rscheme.org>
 *          as part of the RScheme project, licensed for free use.
 *          See <http://www.rscheme.org/> for the latest information.
 *
 * File version:     %I%
 * File mod date:    %E% %U%
 * System build:     %b%
 *
 * Purpose:          Arithmetic and types for 64-bit numbers
 *------------------------------------------------------------------------*/

#ifndef _H_RS_LONGINT
#define _H_RS_LONGINT

#include <rscheme/platform.h>
#include <rscheme/modulo.h>

rs_bool LONG_INT_P( obj thing );

#define int_64_add(a,b) ((a)+(b))
#define int_64_sub(a,b) ((a)-(b))
#define int_64_mul(a,b) ((a)*(b))
#define int_64_quotient(a,b) ((a)/(b))
INT_64 int_64_modulo(INT_64 a, INT_64 b);
#define int_64_remainder(a,b) REMDR(a,b)
#define int_64_and(a, b) ((a) & (b))
#define int_64_or(a, b) ((a) | (b))
#define int_64_xor(a, b) ((a) ^ (b))
#define int_64_not(a) (~(a))
#define int_64_ashr(a, b) (((INT_64)(a))>>(b))
#define int_64_lshr(a, b) (((UINT_64)(a))>>(b))
#define int_64_shl(a, b)  ((a)<<(b))

#define int_64_neg(a) (-(a))
#define int_64_neg_q(a) (((a)<0)?YES:NO)
#define int_64_zero_q(a) (((a)==0)?YES:NO)
#define int_64_eq(a,b) (((a)==(b)) ? YES : NO)
#define int_64_gt(a,b) (((a)>(b)) ? YES : NO)
#define int_64_ge(a,b) (((a)>=(b)) ? YES : NO)
#define int_64_lt(a,b) (((a)<(b)) ? YES : NO)
#define int_64_le(a,b) (((a)<=(b)) ? YES : NO)

#ifndef NDEBUG
INT_64 rawint_to_int_64( INT_WORD a );
#else
#define rawint_to_int_64(x)   ((INT_64)(x))
#endif
INT_WORD int_64_to_rawint( INT_64 a );
#define int_64_to_float(a)    ((IEEE_64)(a))
#define float_to_int_64(x)    ((INT_64)(x))

#define fx2int64(x)  rawint_to_int_64(fx2rawint(x))

obj int_64_compact( INT_64 a );

rs_bool int_64_fit_in_rawint_q( INT_64 a );

obj make_long_int( INT_64 a );

#define extract_int_64(longint) (*((INT_64 *)PTR_TO_DATAPTR(longint)))

/* fills up buffer right-to-left!  buffer starts out pointing
   to the END of the buffer! */

char *int_64_to_string( char *buffer, INT_64 value, unsigned radix );
rs_bool string_to_int_64( char *str, unsigned len, unsigned radix, INT_64 *v );

#endif /* _H_RS_LONGINT */
