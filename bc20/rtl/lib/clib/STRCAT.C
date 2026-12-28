/* opts: -B -Tm2 -O -Z */
/* STRCAT.C: strcat() */
#include <string.h>
#include <_clib4.h>

/* appends src to dest; returns dest */
char *strcat(char *dest, const char *src)
{
	asm	cld
	SAVE_DS
	asm	LES_	di, dest
#if !LDATA
	asm	push	ds
	asm	pop	es
#endif
	asm	mov	dx, di
	asm	xor	al, al
	asm	mov	cx, -1
	asm	repne	scasb
#if LDATA
	asm	push	es
#endif
	asm	lea	si, [di - 1]		/* dest's terminator */
	asm	LES_	di, src
	asm	mov	cx, -1
	asm	repne	scasb
	asm	not	cx			/* src's length with the terminator */
	asm	sub	di, cx
#if LDATA
	asm	push	es
	asm	pop	ds
	asm	pop	es
#endif
	asm	xchg	si, di
	asm	test	si, 1			/* read src by words from an even address */
	asm	jz	even
	asm	movsb
	asm	dec	cx
even:
	asm	shr	cx, 1
	asm	rep	movsw
	asm	jnc	done
	asm	movsb
done:
	asm	xchg	ax, dx
#if LDATA
	asm	mov	dx, es
	RESTORE_DS
#endif
}
