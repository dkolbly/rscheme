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
 *------------------------------------------------------------------------*/

#ifndef _H_HASHFN
#define _H_HASHFN

#include <rscheme/regs.h>

/* 
   These functions [will] assume that `bytes' is word-aligned
   and compute a hash function on an integral number of
   words.
   
   [Actually, for now, they use word operations up to the
   last full word, and then mask to strip out unused bytes.
   The hash function should be endian transparent, also
   (but raw_ci_bytes_hash is very keen on the ASCII char set)
*/

obj raw_bytes_hash( const void *bytes, unsigned length );
obj raw_ci_bytes_hash( const void *bytes, unsigned length );

obj obj_hash( obj x );
obj obj_hash2( obj x, obj y );
obj rehash_fixnum( obj h0 );

UINT_WORD crc_hash( const void *bytes, UINT_WORD length, int case_insense );
UINT_WORD crc_hash_unicode( const UINT_16 *p, UINT_WORD len );
UINT_WORD crc_hash_int( UINT_WORD num );
UINT_WORD crc_hash_int2( UINT_WORD x, UINT_WORD y );

obj hash_unicode_string( obj u_str );

#define hash_string(str) raw_bytes_hash((const void *)string_text(str),\
					string_length(str))
#define hash_string_ci(str) raw_ci_bytes_hash((const void *)string_text(str),\
					string_length(str))

#define NNFIXNUM_MASK         (((1UL<<(WORD_SIZE_BITS-1))-1)&~PRIMARY_TAG_MASK)
#define UINT_WORD_TO_NNHASH(u)  OBJ((((u) & NNFIXNUM_MASK) + FIXNUM_TAG))

#define uint_hash(x)     UINT_WORD_TO_NNHASH( crc_hash_int( (x) ) )
#define uint2_hash(x,y)  UINT_WORD_TO_NNHASH( crc_hash_int2( (x), (y) ) )

#endif
