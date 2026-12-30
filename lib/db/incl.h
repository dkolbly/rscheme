/*-----------------------------------------------------------------*-C-*---
 * Owned by module:  &module;
 *
 * Purpose:          &purpose;
 *------------------------------------------------------------------------*/

#include <rscheme/config.h>
#include <sys/types.h>
#include <limits.h>

#if HAVE_DB3_DB_185_H
#include <db3/db_185.h>
#elif HAVE_DB_DB_H
#include <db/db.h>
#elif HAVE_DB_H
#include <db.h>
#else
#error "DB header not found"
#endif

#include <fcntl.h>
#include <string.h>
