/* opts: -B -Tm2 -O1 */
/* READ.C: read() */
#include <io.h>
#include <fcntl.h>
#include <_asm.h>
#include <_io.h>
#include <_rtldll.h>

#ifndef EARLY30
#define read	__read			/* the library's own name for it */
#endif

/* reads len bytes from handle into buf; in text mode without the carriage returns, and only as far
 * as a Ctrl-Z; the count left, 0 at the end of the file, or -1 with errno set */
int _FARFUNC read(int handle, void *buf, unsigned len)
{
	int got;
	char c;
	_QRTLDataAccess

	if (handle >= _QRTLInstanceData(_nfile))
		return __IOerror(DOS_EBADF);
	if (len + 1 < 2 || (_QRTLInstanceData(_openfd)[handle] & _O_EOF))
		return 0;
	do {
	got = _read(handle, buf, len);
	if ((unsigned)(got + 1) < 2 || !(_QRTLInstanceData(_openfd)[handle] & O_TEXT))
		return got;
	asm	mov	cx, got
	asm	LES_	si, buf
#if !LDATA
	asm	push	ds
	asm	pop	es
#endif
	_DI = _SI;
	_BX = _SI;
	asm	cld
next:
	asm	LODSB_
	asm	cmp	al, CTRL_Z
	asm	je	ctrlz
	asm	cmp	al, 0Dh
	asm	je	cr
	asm	stosb
	asm	loop	next
	asm	jmp	short full
cr:
	asm	loop	next
	asm	push	es			/* the return was the last: one more character */
	asm	push	bx
	asm	mov	ax, 1			/* _read(handle, &c, 1) */
	asm	push	ax
	asm	lea	ax, c
#if LDATA
	asm	push	ss
#endif
	asm	push	ax
	asm	push	word ptr handle
	asm	call	_read
#if LDATA
	asm	add	sp, 8
#else
	asm	add	sp, 6
#endif
	asm	pop	bx
	asm	pop	es
	asm	cld
	_AL = c;
	asm	stosb
full:
	} while (_DI == _BX);			/* nothing but returns */
	goto done;
ctrlz:
	asm	push	bx
	asm	mov	ax, SEEK_CUR		/* lseek(handle, -(long)_CX, SEEK_CUR): back to the Ctrl-Z */
	asm	push	ax
	asm	neg	cx
	asm	sbb	ax, ax
	asm	push	ax
	asm	push	cx
	asm	push	word ptr handle
	asm	call	lseek
	asm	add	sp, 8
	_QRTLInstanceData(_openfd)[handle] |= _O_EOF;
	asm	pop	bx
done:
	asm	sub	di, bx
	asm	xchg	ax, di
	return _AX;
}
