/* opts: -O -Z */
/* UMASK.C: umask() */
#include <io.h>
#include <_io.h>
#include <_rtldll.h>

extern unsigned _notUmask;		/* the permissions umask() leaves on: the complement of its mask */


unsigned umask(unsigned mask)	/* sets the permissions creat() and open() leave out: the old ones */
{
	register unsigned old;
	_QRTLDataAccess

	old = ~_QRTLInstanceData(_notUmask);
	_QRTLInstanceData(_notUmask) = ~mask;
	return old;
}
