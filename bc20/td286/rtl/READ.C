/* opts: -mm */
/* READ.C: read() */
#include <io.h>
#include <fcntl.h>
#include <_asm.h>
#include <_io.h>

/* reads len bytes from handle into buf; in text mode without the carriage returns, and only as far
 * as a Ctrl-Z; the count left, 0 at the end of the file, or -1 with errno set */
int read(int handle, void *buf, unsigned len)
{
	int got;
	char c;

	if (len + 1 < 2 || (_openfd[handle] & _O_EOF))
		return 0;
again:
	got = _read(handle, buf, len);
	if ((unsigned)(got + 1) < 2 || (_openfd[handle] & O_BINARY))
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
	asm	call	far ptr _read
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
	if (_DI == _BX)
		goto again;			/* nothing but returns */
	goto done;
ctrlz:
	asm	push	bx
	asm	mov	ax, SEEK_END		/* lseek(handle, -(long)_CX, SEEK_END): back to the Ctrl-Z. bug (read, not run): only if the file ends with this buffer */
	asm	push	ax
	asm	neg	cx
	asm	sbb	ax, ax
	asm	push	ax
	asm	push	cx
	asm	push	word ptr handle
	asm	call	far ptr lseek
	asm	add	sp, 8
	_openfd[handle] |= _O_EOF;
	asm	pop	bx
done:
	return _DI - _BX;
}
