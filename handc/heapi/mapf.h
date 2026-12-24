#ifndef _H_MAPF
#define _H_MAPF

#include <rscheme/obj.h>

rs_bool mapf_open( const char *path );
void mapf_seek( UINT_WORD offset );
void *mapf_read( UINT_WORD bytes );
void mapf_close( void );

#endif /* _H_MAPF */

