/* opts: -B -Tm2 -O -Z */
/* READA.C: _read() */
#include <io.h>
#include <fcntl.h>
#include <_asm.h>
#include <_io.h>

#ifdef _RTLDLL
#include <_rtldll.h>
#define _openfd (__GetRTLInstanceData()->openfd)
#endif

#if defined(BC30) && defined(_Windows) && !defined(EARLY30)
#define EASYWIN 1                       /* a terminal is EasyWin's window: WCFNCPTR.C has its functions */
extern int (*__ReadBufFPtr)(void *buf, unsigned len);
#endif

#define NO_ACCESS 5		/* the DOS error "access denied" */

/* reads len bytes from handle into buf by DOS, with no text translation; the count read, or -1 with errno set */
int _read(int handle, void *buf, unsigned len)
{
#if defined(BC30) && !defined(EARLY30)
	if (_openfd[handle] & O_WRONLY)
		return __IOerror(NO_ACCESS);
#endif
#ifdef EASYWIN
	if (__ReadBufFPtr != NULL && isatty(handle))
		return (*__ReadBufFPtr)(buf, len);
#endif
	PUSH_DS
	asm	mov	ah, 3Fh
	asm	mov	bx, handle
	asm	mov	cx, len
	asm	LDS_	dx, buf
	asm	int	21h
	POP_DS
	asm	jc	failed
	return _AX;
failed:
	return __IOerror(_AX);
}
