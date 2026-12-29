/* opts: -mm */
/* STRICMP.C: stricmp() */
#include <string.h>
#include <_asm.h>

/* strcmp() with small letters taken as capitals */
int stricmp(const char *s1, const char *s2)
{
#if SAVES_DS
	asm	mov	dx, ds
#endif
#if !LDATA
	asm	mov	ax, ds
	asm	mov	es, ax
#endif
	asm	cld
	asm	LDS_	si, s1
	asm	LES_	di, s2
	asm	xor	ax, ax
	asm	mov	bx, ax
	asm	mov	cx, 'az'
next:
	asm	lodsb
	asm	mov	bl, ES_ [di]
	asm	or	al, al
	asm	jz	differ
	asm	scasb
	asm	je	next
	asm	cmp	al, ch
	asm	jb	upper1
	asm	cmp	al, cl
	asm	ja	upper1
	asm	sub	al, 'a' - 'A'
upper1:
	asm	cmp	bl, ch
	asm	jb	upper2
	asm	cmp	bl, cl
	asm	ja	upper2
	asm	sub	bl, 'a' - 'A'
upper2:
	asm	cmp	al, bl
	asm	je	next
differ:
	asm	sub	ax, bx
#if SAVES_DS
	asm	mov	ds, dx
#endif
	return _AX;
}
