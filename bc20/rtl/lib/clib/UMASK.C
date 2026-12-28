/* opts: -O -Z */
/* UMASK.C: umask() */
#include <io.h>
#include <_io.h>

unsigned umask(unsigned mask)	/* sets the permissions creat() and open() leave out: the old ones */
{
	register unsigned old;

	old = ~_notUmask;
	_notUmask = ~mask;
	return old;
}
