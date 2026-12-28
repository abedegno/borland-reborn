/* opts: -O -Z -Vs */
/* fstreambase's destructor. */
#include <fstream.h>

/* The filebuf's own destructor closes the file. */
cdecl fstreambase::~fstreambase()
{
}
