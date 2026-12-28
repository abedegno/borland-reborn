/* opts: -O -Z -Vs */
/* filebuf's destructor, and the default file protection. */
#include <fstream.h>
#include <sys\stat.h>

/* The protection of a new file when the caller names none. */
const int filebuf::openprot = S_IREAD | S_IWRITE;

/* Closes a file the filebuf opened (attach leaves mode 0); an attached one is only flushed. */
cdecl filebuf::~filebuf()
{
    if (mode)
        close();
    else
        overflow(EOF);
}
