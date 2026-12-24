/*-----------------------------------------------------------------*-C-*---
 * Purpose:          define the interface to the rdln subsystem
 *------------------------------------------------------------------------*/

#ifndef _H_RSEDITINP_RDLN
#define _H_RSEDITINP_RDLN

#include <rscheme/obj.h>

rs_bool rdln_isa_tty( void );
rs_bool rdln_enabled( void );
void rdln_add_history( obj str );
obj read_console_line( obj completions_list, const char *prompt );

#endif /* _H_RSEDITINP_RDLN */
