/* opts: -B -Tm2 -O -Z */
/* STRUPR.C: strupr() */
#include <string.h>
#include <_clib4.h>

/* changes the letters of s to upper case; returns s */
char *strupr(char *s)
{
	asm	cld
	SAVE_DS
	asm	LDS_	si, s
	asm	mov	dx, si
	asm	jmp	short next
letter:
	asm	sub	al, 'a'
	asm	cmp	al, 'Z' - 'A'
	asm	ja	next
	asm	add	al, 'A'
	asm	mov	[si - 1], al
next:
	asm	lodsb
	asm	and	al, al
	asm	jnz	letter
	asm	xchg	ax, dx
#if LDATA
	asm	mov	dx, ds
	RESTORE_DS
#endif
}
