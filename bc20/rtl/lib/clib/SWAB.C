/* opts: -B -Tm2 -O -Z */
/* SWAB.C: swab() */
#include <stdlib.h>
#include <_clib4.h>

/* copies nbytes / 2 words from from to to with the bytes of each exchanged */
void swab(char *from, char *to, int nbytes)
{
	asm	mov	cx, nbytes
	asm	shr	cx, 1
	asm	jcxz	done
#if LDATA
	SAVE_DS
#else
	asm	push	ds
	asm	pop	es
#endif
	asm	cld
	asm	LES_	di, to
	asm	LDS_	si, from
next:
	asm	lodsw
	asm	xchg	ah, al
	asm	stosw
	asm	loop	next
	RESTORE_DS
done:	;
}
