/* opts: -B -Tm2 -O -Z */
/* OPENA.C: _open() */
#include <io.h>
#include <fcntl.h>
#include <_asm.h>
#include <_io.h>
#include <_rtldll.h>

/* the bits of oflag that only open() knows */
#ifdef BC30
#define CREATING	(O_CREAT | O_TRUNC | O_EXCL | O_TEXT)
#else
#define CREATING	(O_CREAT | O_TRUNC | O_EXCL)
#endif

/* opens a file by DOS, with oflag's access (O_RDONLY ...) and sharing bits; the handle, or -1 with errno set */
int _open(const char *path, int oflag)
{
	int fd;

	asm	mov	al, 1			/* DOS: write only */
	asm	mov	cx, oflag
	asm	test	cx, O_WRONLY
	asm	jnz	open
	asm	mov	al, 2			/* DOS: read and write */
	asm	test	cx, O_RDWR
	asm	jnz	open
	asm	mov	al, 0			/* DOS: read only */
open:
	PUSH_DS
	asm	LDS_	dx, path
	asm	mov	cl, 0F0h		/* the sharing bits are DOS's own */
	asm	and	cl, byte ptr oflag
	asm	or	al, cl
	asm	mov	ah, 3Dh
	asm	int	21h
	POP_DS
	asm	jc	failed
	asm	mov	fd, ax
	_RTLInstanceData(_openfd)[fd] = (oflag & ~CREATING) | O_BINARY;
	return fd;
failed:
	return __IOerror(_AX);
}
