/*-----------------------------------------------------------------*-C-*---
 * Purpose:          code for "generic" hash tables (any hash-fn, any eq-fn)
 *------------------------------------------------------------------------*/

#include <rscheme/hashmain.h>
#include <rscheme/runtime.h>
#include <rscheme/vinsns.h>
#include <rscheme/rsmodule.h>
#include "htstruct.h"

#ifndef NULL
#ifdef __cplusplus
#define NULL (0)
#else
#define NULL ((void *)0)
#endif
#endif

#include "generic.ci"

static const struct function_descr * const (fn_tab[]) = {
    &generic_lookup_descr,
    &generic_remove_descr,
    &generic_insert_descr,
    &generic_probe_descr,
    NULL };

struct part_descr rscheme_hasht_part = { 
    9502, 
    &module_rscheme, 
    fn_tab,
    "rscheme-hasht",
    0,
    NULL };
