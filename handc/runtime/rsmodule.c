/*-----------------------------------------------------------------*-C-*---
 * Purpose:          "RScheme" C module defn, to include runtime and hasht parts
 *------------------------------------------------------------------------*/

#include <rscheme/linktype.h>
#include <rscheme/rsmodule.h>
#include <rscheme/scheme.h>

/****************************************************/

static struct part_descr * const (tab[]) = {
    &rscheme_hasht_part,
    &rscheme_runtime_part,
    (struct part_descr *)0 };

struct module_descr module_rscheme = { 
               /* name */  "RScheme", 
              /* parts */  tab,
          /* num_roots */  NUM_RSCHEME_GLOBALS,
        /* root_vector */  rscheme_global,
       /* roots (info) */  NULL,
      /* bc_extensions */  NULL,
  /* num_bc_extensions */  0 };
