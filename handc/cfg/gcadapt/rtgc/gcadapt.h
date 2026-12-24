/* interface to the garbage collector */

#include <rscheme/gcserver.h>

int gc_for_each( int (*fn)( void *info, void *heap_obj ), void *info );
