/* opts: -mm */
/* STRCMP.C: strcmp() */
#include <string.h>
#include <_asm.h>

/* less than, equal to or greater than 0 as s1 is to s2, by unsigned characters */
int strcmp(const char *s1, const char *s2)
{
#if SAVES_DS
	asm	mov	dx, ds
#endif
#if !LDATA
	asm	mov	ax, ds
	asm	mov	es, ax
#endif
	asm	cld
	asm	xor	ax, ax
	asm	mov	bx, ax
	asm	LES_	di, s2
	asm	mov	si, di
	asm	xor	al, al
	asm	mov	cx, -1
	asm	repne	scasb
	asm	not	cx			/* compare at most s2 and its terminator */
	asm	mov	di, si
	asm	LDS_	si, s1
	asm	repe	cmpsb
	asm	mov	al, [si - 1]
	asm	mov	bl, ES_ [di - 1]
	asm	sub	ax, bx
#if SAVES_DS
	asm	mov	ds, dx
#endif
	return _AX;
}
