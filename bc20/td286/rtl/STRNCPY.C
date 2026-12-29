/* opts: -mm */
/* STRNCPY.C: strncpy() */
#include <string.h>
#include <_asm.h>

/* copies at most maxlen characters of src to dest and fills up with zeros; returns dest */
char *strncpy(char *dest, const char *src, size_t maxlen)
{
#if !LDATA
	asm	mov	ax, ds
	asm	mov	es, ax
#endif
	asm	cld
	asm	LES_	di, src
	asm	mov	si, di
	asm	xor	al, al
	asm	mov	bx, maxlen
	asm	mov	cx, bx
	asm	repne	scasb
	asm	sub	bx, cx			/* bx: to copy, cx: to fill */
#if LDATA
	SAVE_DS
	asm	mov	di, es
	asm	mov	ds, di
#endif
	asm	LES_	di, dest
	asm	xchg	cx, bx
	asm	rep	movsb
	asm	mov	cx, bx
	asm	rep	stosb
	RESTORE_DS
	return dest;
}
