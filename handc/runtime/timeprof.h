#ifndef _H_RS_TIMEPOINT
#define _H_RS_TIMEPOINT

#ifdef TIMEPOINT
void timepoint( int id );
#else
#define timepoint(id) do {} while (0)
#endif

void start_timepoints( unsigned cap );
void flush_timepoints( const char *file );

#endif /* _H_RS_TIMEPOINT */
