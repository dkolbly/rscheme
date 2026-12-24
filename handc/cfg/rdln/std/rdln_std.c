/*-----------------------------------------------------------------*-C-*---
 * Purpose:          interface to stdio to serve role of readline library
 *------------------------------------------------------------------------*/

#include <rscheme/obj.h>
#include <rscheme/rdln.h>

rs_bool rdln_isa_tty( void )
{
  return YES;
}

rs_bool rdln_enabled( void )
{
  return NO;
}

void rdln_add_history( obj str )
{
}

obj read_console_line( obj completions, const char *prompt )
{
  return ZERO;
}
