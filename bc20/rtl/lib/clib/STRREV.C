/* opts: -B -Tm2 -O -Z */
/* STRREV.C: strrev() */
#include <string.h>
#include <_clib4.h>

/* turns s round in place; returns s */
char *strrev(char *s)
{
	asm	cld
	SAVE_DS
	asm	LDS_	si, s
	asm	mov	dx, si
	asm	mov	di, si
	asm	push	ds
	asm	pop	es
	asm	xor	al, al
	asm	mov	cx, -1
	asm	repne	scasb
	asm	cmp	cx, -2			/* an empty string */
	asm	je	done
	asm	dec	di
	asm	dec	di
	asm	xchg	si, di			/* si: the last character, di: the first */
	asm	jmp	short check
swap:
	asm	mov	al, [di]
	asm	xchg	al, [si]
	asm	stosb
	asm	dec	si
check:
	asm	cmp	di, si
	asm	jb	swap
done:
	asm	xchg	ax, dx
#if LDATA
	asm	mov	dx, ds
	RESTORE_DS
#endif
}
