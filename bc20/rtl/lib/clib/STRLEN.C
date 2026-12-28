/* opts: -B -Tm2 -O -Z */
/* STRLEN.C: strlen() */
#include <string.h>
#include <_clib4.h>

/* the length of s; in the far data models a null pointer has length 0 */
size_t strlen(const char *s)
{
#if !LDATA
	_ES = _DS;
#endif
	asm	LES_	di, s
	asm	xor	ax, ax
#if LDATA
	asm	cmp	ax, word ptr s + 2
	asm	jne	scan
	asm	cmp	ax, di
	asm	je	done
scan:
#endif
	asm	cld
	asm	mov	cx, -1
	asm	repne	scasb
	asm	xchg	ax, cx
	asm	not	ax
	asm	dec	ax
done:
	return _AX;
}
