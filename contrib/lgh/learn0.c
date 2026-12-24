#include "lgh.h"

int main( int argc, const char **argv )
{
  lgh_startup(0);
  lgh_eval( "(display \"Hello, RScheme-LGH\\n\")" );
  return 0;
}
