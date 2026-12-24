#include <rscheme/scheme.h>
#include <rscheme/linktype.h>
#include <rscheme/smemory.h>

jump_addr template_unstub( obj the_template )
{
  /* no stubbing, so it's already unstubbed */
  return OBJ_TO_JUMP_ADDR( gvec_ref( the_template, SLOT(0) ) );
}
