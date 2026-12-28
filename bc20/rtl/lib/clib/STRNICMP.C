/* opts: -B -Tm2 -O -Z */
/* STRNICMP.C: strnicmp() */
#include <string.h>
#include <_clib4.h>

/* stricmp() of at most maxlen characters */
int strnicmp(const char *s1, const char *s2, size_t maxlen)
{
#if LDATA
	asm	push	ds
#else
	_ES = _DS;
#endif
	asm	cld
	asm	LDS_	si, s1
	asm	LES_	di, s2
	asm	mov	cx, maxlen
	asm	xor	ax, ax
	asm	mov	bx, ax
	asm	mov	dx, 'az'
next:
	asm	jcxz	differ
	asm	lodsb
	asm	mov	bl, ES_ [di]
	asm	or	al, al
	asm	jz	differ
	asm	scasb
	asm	loope	next
	asm	cmp	al, dh
	asm	jb	upper1
	asm	cmp	al, dl
	asm	ja	upper1
	asm	sub	al, 'a' - 'A'
upper1:
	asm	cmp	bl, dh
	asm	jb	upper2
	asm	cmp	bl, dl
	asm	ja	upper2
	asm	sub	bl, 'a' - 'A'
upper2:
	asm	cmp	al, bl
	asm	je	next
differ:
	asm	sub	ax, bx
	POP_DS
	return _AX;
}
