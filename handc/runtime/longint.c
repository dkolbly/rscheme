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

#include <assert.h>
#include <inttypes.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>

#ifdef UNIT_TEST
#include <stdlib.h>
#include <string.h>
#endif

#include <rscheme/obj.h>
#include <rscheme/smemory.h>
#include <rscheme/scheme.h>

#include "longint.h"

#define RAWINT_SIGN_BITNUM (RAWINT_SIZE_BITS - 1)

static void printit( char *name, INT_64 val )
{
  char buf[70];
  printf( "%-5s %#" PRIx64 " (%g) (%s)\n",
	  name, val,
	 int_64_to_float(val),
	 (name[0] == '*') ? "--"
	 : int_64_to_string(buf+25,val,10));
}

#ifndef UNIT_TEST

rs_bool LONG_INT_P( obj thing )
{
  return OBJ_ISA_PTR_OF_CLASS(thing,long_int_class);
}

obj make_long_int( INT_64 a )
{
  obj longint = make_bvec( long_int_class, sizeof(INT_64) );
  *((INT_64 *)PTR_TO_DATAPTR(longint)) = a;
  return longint;
}

obj int_64_compact( INT_64 a )
{
  if (int_64_fit_in_rawint_q(a))
    return rawint2fx( int_64_to_rawint(a) );
  else
    {
      obj longint = make_bvec( long_int_class, sizeof(INT_64) );
      *((INT_64 *)PTR_TO_DATAPTR(longint)) = a;
      return longint;
    }
}

// For uint's that don't fit in a fixnum.
// This is a library routine for external code, and is not used by rs itself.
obj uint_32_big( UINT_WORD a )
{
  return make_long_int( a );
}

#endif // ! UNIT_TEST

#ifndef NDEBUG

INT_64 rawint_to_int_64( INT_WORD a )
{
  assert(((UINT_WORD) a >> RAWINT_SIGN_BITNUM) == 7
	 || ((UINT_WORD) a >> RAWINT_SIGN_BITNUM) == 0);
  return a;
}

#endif

INT_WORD int_64_to_rawint( INT_64 a )
{
  if (((a >> RAWINT_SIGN_BITNUM) & 1) != 0)
    return a | ((INT_WORD) 7 << RAWINT_SIGN_BITNUM);
  else
    return a & ((~(UINT_WORD) 0) >> 3);
}

rs_bool int_64_fit_in_rawint_q( INT_64 a )
{
  /* Look at all 64 bits, even when INT_WORD is only 32 bits wide. */
  if ((a >> RAWINT_SIGN_BITNUM) == 0
      || (a >> RAWINT_SIGN_BITNUM) == -1)
    return YES;
  else
    return NO;
}

/*
   The sign convention for the C operator `%' is
   implementation dependent,

   "Remainder and modulo differ on negative arguments ---
    the remainder is either zero or has the sign of the dividend,
    while the modulo always has the sign of the divisor."

				    -- Revised^4 Scheme, p.22
*/

INT_64 int_64_modulo( INT_64 a, INT_64 b )
{
  UINT_64 abs_b;
  int a_neg = a < 0;
  int b_neg = b < 0;
  INT_64 rem;

  if (a_neg)
    a = -a;

  if (b_neg)
    abs_b = -b;
  else
    abs_b = b;

  rem = ((UINT_64) a) % abs_b;

  if (rem == 0)
    return rem;

  /*
   *  we've done |a|/|b| and gotten Q' and R'
   *  (ie, Q' = floor(|a|/|b|)
   *   and Q' * |b| + R' = |a|)
   *
   *  if SGN(a) != SGN(b)
   *  then the quotient a/b is negative,
   *  and hence floor(a/b) = - (floor(|a|/|b|) + 1)
   *
   *  (UNLESS |a|%|b| == 0, that is)
   *
   *  	therefore, since, R = a - Q b
   *  	and Q' = floor(|a|/|b|)
   *  	    Q = - (Q' + 1)
   *
   *   note R = a - Q b
   *          = a + (Q' + 1)b
   *       	  = a + Q'b + b
   *
   *  but R' = |a| - Q' |b|
   *
   *  assume a<0
   *    then |a| = -a, and |b| = b
   *    so R' = -a - Q'b
   *          = -(a + Q'b)
   *    since R = a + Q'b + b
   *       	    = -R' + b
   *       	    = b - R'
   *
   *  on the other hand, assume b<0
   *    then |a| = a, and |b| = -b
   *    so R' = a + Q'b
   *   since R = a + Q'b + b
   *       	   = R' + b
   *	   = b + R'
   */

  if (a_neg)
    {
      if (b_neg)
	{
	  /* a<0 & b<0  => Q>=0 & R=-R' */
	  return -rem;
	}
      else
	{
	  /* a<0 & b>=0  => Q<0 & R = b - R' */
	  return b - rem;
	}
    }
  else
    {
      if (b_neg)
	{
	  /* a>=0 & b<0  => Q<0 & R = b + R' */
	  return b + rem;
	}
      else
	{
	  /* a>=0 & b>=0  => Q>=0 & R = R' */
	  return rem;
	}
    }
}

// The next few routines are used by int_64_to_string, string_to_int_64,
// so they are also used by HAVE_INT_64.

struct INT_64_div2 {
  INT_64 quotient;
  INT_64 remainder;
};

static struct INT_64_div2 int_64_divu( INT_64 a, INT_64 b )
{
  UINT_64 ua = a, ub = b;
  struct INT_64_div2 r;

  r.quotient = ua / ub;
  r.remainder = ua % ub;
  return r;
}

static INT_64 int_64_umul_16( INT_64 a, UINT_16 b )
{
  UINT_64 ua = a;
  return ua * b;
}

static struct INT_64_div2 int_64_divu_16( INT_64 a, UINT_16 b )
{
  return int_64_divu( a, b );
}

static INT_64 int_64_add_16( INT_64 a, INT_16 b )
{
  return a + b;
}

#ifdef UNIT_TEST
static const unsigned char digit_values[256] = {
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
     0,  1,  2,  3,   4,  5,  6,  7,   8,  9, 99, 99,  99, 99, 99, 99,
    99, 10, 11, 12,  13, 14, 15, 16,  17, 18, 19, 20,  21, 22, 23, 24,
    25, 26, 27, 28,  29, 30, 31, 32,  33, 34, 35, 99,  99, 99, 99, 99,
    99, 10, 11, 12,  13, 14, 15, 16,  17, 18, 19, 20,  21, 22, 23, 24,
    25, 26, 27, 28,  29, 30, 31, 32,  33, 34, 35, 99,  99, 99, 99, 99,

    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,
    99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99,  99, 99, 99, 99 };
static const char value_digits[37] = "0123456789abcdefghijklmnopqrstuvwxyz";
#else
extern const unsigned char digit_values[256];
extern const char value_digits[37];
#endif

#define digit_value(ch) digit_values[ch]

// string_to_int_64 and int_64_to_string are intentionally used on both
// 32 and 64 bit platforms.

rs_bool string_to_int_64( char *str, unsigned len, unsigned radix, INT_64 *v )
{
  INT_64 accum;
  rs_bool neg = NO;
  char *lim = str + len;

  static INT_64 preq;
  static UINT_16 prem;
  static unsigned q_cache = 0;

  if (q_cache != radix)
    {
      struct INT_64_div2 pre;

      /* fill the pre-multiply cache */

      accum = INT64_MIN;
      pre = int_64_divu_16( accum, radix );

      preq = pre.quotient;
      prem = int_64_to_rawint( pre.remainder );
      q_cache = radix;
    }

  if (*str == '-')
    {
      str++;
      neg = YES;
    }
  else if (*str == '+')
    {
      str++;
    }

  if (str >= lim)
    return NO;  /* no digits */

  accum = 0;

  while (str < lim)
    {
      unsigned i;
      unsigned ch;
      INT_64 n;

      ch = *str++;
      i = digit_value(ch);
      if (i >= radix)
	{
	  return NO;
	}
      /* make sure the accumulator has room for the multiply-add */
      
      if (int_64_gt( accum, preq )
	  || (int_64_eq( accum, preq )
	      && ((i > prem) || ((i == prem) && !neg))))
	{
	  /* overflow */
	  return NO;
	}

      n = int_64_add_16( int_64_umul_16( accum, radix ), i );
      if (int_64_gt(accum,n))
	{
	  /* must have overflowed! */
	  return NO;
	}
      accum = n;
    }
  if (neg)
    *v = int_64_neg( accum );
  else
    *v = accum;
  return YES;
}

/* fills up buffer right-to-left!  buffer starts out pointing
   to the END of the buffer! */

char *int_64_to_string( char *buffer, INT_64 value, unsigned radix )
{
  rs_bool neg;

  *--buffer = 0;
  neg = int_64_neg_q(value);
  if (neg)
    value = int_64_neg(value);

  if (int_64_zero_q(value))
	*--buffer = '0';
  else
    {
      while (!int_64_zero_q(value))
	{
	  struct INT_64_div2 d = int_64_divu_16( value, radix );

	  /*printit( "*part", value );*/
	  *--buffer = value_digits[int_64_to_rawint(d.remainder)];
	  value = d.quotient;
	}
      if (neg)
	*--buffer = '-';
    }
  return buffer;
}


#ifdef UNIT_TEST

void scheme_error( const char *msg, unsigned num_args, ... ) _rs_noreturn
{
  printf( "error: %s\n", msg );
  exit(1);
}


int main( int argc, const char **argv )
{
  INT_64 a, b, c;
  struct INT_64_div2 d;
  int i;
  unsigned radix = 10;
  
  for (i=1; i<argc; i++)
    {
      rs_bool ok;
      
      if (argv[i][0] == '-' && argv[i][1] == 'r')
	radix = atoi( argv[i]+2 );
      else
	{
	  ok = string_to_int_64( (char *)argv[i], strlen(argv[i]), radix, &a );
	  
	  printf( "'%s' => ", argv[i] );
	  
	  if (ok)
	    printit( "val", a );
	  else
	    printf( "**ERROR**\n" );
	}
    }
  if (argc > 1)
    return 0;

  a = rawint_to_int_64( 999101 );
  b = rawint_to_int_64( -200000 );
  c = int_64_add( a, b );
  printit( "a", a );
  printit( "b", b );
  printit( "a+b", c );

  putchar( '\n' );
  a = rawint_to_int_64( 0x3456789a );
  b = rawint_to_int_64( 0x10000000 );
  printit( "a", a );
  printit( "b", b );
  c = int_64_mul( a, b );
  printit( "a*b", c );

  c = int_64_add( c, 1 );
  d = int_64_divu( c, a );
  printit( "(c+1)/a", d.quotient );
  printit( "(c+1)%a", d.remainder );

  putchar( '\n' );
  c = rawint_to_int_64( 1234567890 );
  a = rawint_to_int_64( 10 );
  d = int_64_divu( c, a );
  printit( "c", c );
  printit( "a", a );
  printit( "c/a", d.quotient );
  printit( "c%a", d.remainder );

  putchar( '\n' );
  a = rawint_to_int_64( 731234512 );
  b = rawint_to_int_64( 123456 );
  c = rawint_to_int_64( 1234567890 );
  printit( "a", a );
  printit( "b", b );
  printit( "c", c );
  c = int_64_add( b, int_64_mul( c, a ) );
  printit( "c=b+(c*a)", c );
  d = int_64_divu( c, a );
  printit( "c/a", d.quotient );
  printit( "c%a", d.remainder );

  printf( "\n`remainder(13,4)'\n" );
  for (i=0; i<4; i++)
    {
      char temp[8];
      sprintf( temp, "%c/%c", (i & 1) ? '-' : '+', (i & 2) ? '-' : '+' );

      a = rawint_to_int_64( ((i & 1) ? -1 : 1) * 13 );
      b = rawint_to_int_64( ((i & 2) ? -1 : 1) * 4 );
      c = int_64_remainder( a, b );
      printit( temp, c );
    }

  printf( "\n`modulo(13,4)'\n" );
  for (i=0; i<4; i++)
    {
      char temp[8];
      sprintf( temp, "%c/%c", (i & 1) ? '-' : '+', (i & 2) ? '-' : '+' );

      a = rawint_to_int_64( ((i & 1) ? -1 : 1) * 13 );
      b = rawint_to_int_64( ((i & 2) ? -1 : 1) * 4 );
      c = int_64_modulo( a, b );
      printit( temp, c );
    }

  printf( "\n`ashr'\n");
  a = rawint_to_int_64(0xE0000000);
  printit( "a" , a);
  c = int_64_ashr(a, 6);
  printit("a>>6", c);

  printf( "\n`lshr'\n");
  a = rawint_to_int_64(0xE0000000);
  printit( "a" , a);
  c = int_64_lshr(a, 6);
  printit("a>>6", c);

  printf( "\n`shl'\n");
  a = rawint_to_int_64(0xE0000000);
  printit( "a" , a);
  c = int_64_shl(a, 6);
  printit("a<<6", c);
}

#endif

