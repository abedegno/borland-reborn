/* opts: -O1 */
/* SPLITPTH.C: _fnsplit() is fnsplit() of FNSPLIT.C under a name for the library itself; _splitpath() is the same for
   Microsoft's programs, without the result */
#define fnsplit		_fnsplit
#include "FNSPLIT.C"
#include <_rtldll.h>

void _FARFUNC _splitpath(const char *path, char *drive, char *dir, char *name, char *ext)
{
	_fnsplit(path, drive, dir, name, ext);
}
