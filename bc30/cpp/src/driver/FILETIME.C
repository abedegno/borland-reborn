/* segment: 1 at 1519 */
/* in BCC: 2 at 04EB */
/* in the IDE: 149 at 1307 */
/* FILETIME.C: the time of a file */
#include "TREES.H"
#include "FILES.H"

long far pascal FILE_TIME(char far *name)
{
    struct FoundFile found;

    if (FINDFIRST(name, &found, 0) == 0)
        return (unsigned long) found.date << 16 | found.time;
    return 0;
}
