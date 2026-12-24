/*-----------------------------------------------------------------*-C-*---
 * Purpose:          the "RScheme" module, standard runtime system
 *------------------------------------------------------------------------*/

/*
 *   Provide access to the RScheme Runtime Module
 *   and it's constituent parts
 *
 */

#ifndef _H_RSMODULE
#define _H_RSMODULE

#include <rscheme/linktype.h>

extern struct part_descr       rscheme_runtime_part;  /* 9501 */
extern struct part_descr       rscheme_hasht_part;    /* 9502 */

extern struct module_descr     module_rscheme;

#endif /* _H_RSMODULE */
