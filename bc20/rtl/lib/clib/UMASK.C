/* opts: -O -Z */
/* UMASK.C: umask() */
#include <io.h>
#include <_io.h>

#ifdef _RTLDLL
#include <_rtldll.h>
#define _notUmask (rtl->notUmask)
#else
extern unsigned _notUmask;		/* the permissions umask() leaves on: the complement of its mask */
#endif


unsigned umask(unsigned mask)	/* sets the permissions creat() and open() leave out: the old ones */
{
	register unsigned old;
#ifdef _RTLDLL
	struct _RTLData far *rtl = __GetRTLInstanceData();
#endif

	old = ~_notUmask;
	_notUmask = ~mask;
	return old;
}
