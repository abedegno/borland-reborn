/* opts: -B -Tm2 -O -Z */
/* WRITEA.C: _write() */
#include <io.h>
#include <fcntl.h>
#include <_asm.h>
#include <_io.h>
#include <_rtldll.h>

#if defined(BC30) && defined(_Windows) && !defined(EARLY30)
#define EASYWIN 1                       /* a terminal is EasyWin's window: WCFNCPTR.C has its functions */
extern void (*__WriteBufFPtr)(const void *buf, unsigned len);
#endif

#define NO_ACCESS 5		/* the DOS error "access denied" */

/* writes len bytes of buf to handle by DOS, with no text translation; the count written, or -1 with errno set */
#if __BORLANDC__ >= 0x400	/* as in 3.0's io.h; programs of 3.0 made with 2.0's compiler have that one's */
int _write(int handle, const void *buf, unsigned len)
#else
int _write(int handle, void *buf, unsigned len)
#endif
{
	_QRTLDataAccess

#ifndef BC30
	if (_QRTLInstanceData(_openfd)[handle] & O_APPEND)
		lseek(handle, 0L, SEEK_END);
#endif
#if defined(BC30) && !defined(EARLY30)
	if (_QRTLInstanceData(_openfd)[handle] & O_RDONLY)
		return __IOerror(NO_ACCESS);
#endif
#ifdef EASYWIN
	if (__WriteBufFPtr != NULL && isatty(handle)) {
		(*__WriteBufFPtr)(buf, len);
		return len;
	}
#endif
	PUSH_DS
	asm	mov	ah, 40h
	asm	mov	bx, handle
	asm	mov	cx, len
	asm	LDS_	dx, buf
	asm	int	21h
	POP_DS
	asm	jc	failed
	asm	push	ax
	_QRTLInstanceData(_openfd)[handle] |= O_CHANGED;
	asm	pop	ax
	return _AX;
failed:
	return __IOerror(_AX);
}
