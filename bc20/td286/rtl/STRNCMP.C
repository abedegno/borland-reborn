/* opts: -mm */
/* STRNCMP.C: strncmp() */
#include <string.h>
#include <_asm.h>

/* strcmp() of at most maxlen characters */
int strncmp(const char *s1, const char *s2, size_t maxlen)
{
#if SAVES_DS
	asm	mov	dx, ds
#endif
#if !LDATA
	asm	mov	ax, ds
	asm	mov	es, ax
#endif
	asm	cld
	asm	LES_	di, s2
	asm	mov	si, di
	asm	mov	ax, maxlen
	asm	mov	cx, ax
	asm	jcxz	done
	asm	mov	bx, ax
	asm	xor	al, al
	asm	repne	scasb
	asm	sub	bx, cx			/* compare at most s2 and its terminator */
	asm	mov	cx, bx
	asm	mov	di, si
	asm	LDS_	si, s1
	asm	repe	cmpsb
	asm	mov	al, [si - 1]
	asm	mov	bl, ES_ [di - 1]
	asm	xor	ah, ah
	asm	mov	bh, ah
	asm	sub	ax, bx
done:
#if SAVES_DS
	asm	mov	ds, dx
#endif
	return _AX;
}
