/* opts: -O1 */
/* SRCHPATH.C: searchpath(), which looks for a file in the directories of PATH */
#include <dir.h>
#include <_dir.h>

char *searchpath(const char *file)
{
	return __searchpath((char *)file, 1);
}
