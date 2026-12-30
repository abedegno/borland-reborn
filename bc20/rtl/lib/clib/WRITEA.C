/* opts: -B -Tm2 -O -Z */
/* WRITEA.C: _write() */
#include <io.h>
#include <fcntl.h>
#include <_asm.h>
#include <_io.h>

#define NO_ACCESS 5		/* the DOS error "access denied" */

/* writes len bytes of buf to handle by DOS, with no text translation; the count written, or -1 with errno set */
int _write(int handle, void *buf, unsigned len)
{
#ifndef BC30
	if (_openfd[handle] & O_APPEND)
		lseek(handle, 0L, SEEK_END);
#endif
#if defined(BC30) && !defined(EARLY30)
	if (_openfd[handle] & O_RDONLY)
		return __IOerror(NO_ACCESS);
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
	_openfd[handle] |= O_CHANGED;
	asm	pop	ax
	return _AX;
failed:
	return __IOerror(_AX);
}
