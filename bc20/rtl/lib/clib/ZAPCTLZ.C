/* opts: -B -Tm2 -O -Z */
/* ZAPCTLZ.C: __trimCtlZ() and __appendCtlZ() */
#include <io.h>
#include <_clib4.h>

#define CTRL_Z	0x1A

/* goes to the last byte of the file; its position */
static long pascal near LastByte(int handle)
{
	asm	mov	bx, handle
	asm	mov	cx, -1
	asm	mov	dx, cx
	asm	mov	ax, 4202h
	asm	int	21h
}

/* the next byte of the file, or 0 */
static char pascal near NextByte(int handle)
{
	char c = 0;

	PUSH_DS
	asm	mov	bx, handle
	asm	mov	cx, 1
#if LDATA
	asm	push	ss
	asm	pop	ds
#endif
	asm	lea	dx, c
	asm	mov	ah, 3Fh
	asm	int	21h
	POP_DS
	return c;
}

/* cuts a Ctrl-Z off the end of the file, and goes to its start */
void pascal near __trimCtlZ(int handle)
{
	LastByte(handle);
	asm	push	dx
	asm	push	ax
	if (NextByte(handle) == CTRL_Z) {
		LastByte(handle);
		asm	mov	bx, handle
		asm	sub	cx, cx		/* a write of no bytes ends the file here */
		asm	sub	dx, dx
		asm	mov	ah, 40h
		asm	int	21h
	}
	asm	mov	bx, handle
	asm	pop	dx
	asm	pop	cx
	asm	mov	ax, 4200h
	asm	int	21h
	lseek(handle, 0L, SEEK_SET);
}

/* adds a Ctrl-Z to the end of the file when it has none */
void pascal near __appendCtlZ(int handle)
{
	char c = CTRL_Z;

	LastByte(handle);
	if (NextByte(handle) != CTRL_Z) {
		PUSH_DS
		asm	mov	bx, handle
		asm	mov	cx, 1
#if LDATA
		asm	push	ss
		asm	pop	ds
#endif
		asm	lea	dx, c
		asm	mov	ah, 40h
		asm	int	21h
		POP_DS
	}
}
