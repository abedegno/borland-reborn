/* opts: -B -Tm2 -O -Z */
/* STRSTR.C: strstr() */
#include <string.h>
#include <_clib4.h>

/* the first place s2 is in s1, or NULL; s1 when s2 is empty */
char *strstr(const char *s1, const char *s2)
{
	if ((_AX = *s2) == 0)
		return (char *)s1;
#if LDATA
	asm	push	ds
#else
	_ES = _DS;
#endif
	asm	cld
	asm	LES_	di, s1
#if LDATA
	asm	push	es
#endif
	_BX = _DI;
	_AX = 0;
	_CX = -1;
	asm	repne	scasb
	asm	not	cx
	asm	xchg	cx, dx			/* dx: s1's length with the terminator */
	asm	LES_	di, s2
#if LDATA
	asm	push	es
#endif
	_BP = _DI;			/* bp: s2; the arguments are out of reach from here */
	_AX = 0;
	_CX = -1;
	asm	repne	scasb
	_CX++;
	asm	not	cx			/* cx: s2's length */
#if LDATA
	asm	pop	ds
	asm	pop	es
#endif
again:						/* bx: where to go on in s1 */
	_SI = _BP;
	asm	lodsb
	asm	xchg	di, bx
	asm	xchg	cx, dx
	asm	repne	scasb			/* s2's first character */
	_BX = _DI;
	asm	jne	missing
	if (_CX < _DX) {			/* no room for the rest of s2 */
missing:
#if LDATA
		_BX = 0;
		_ES = _BX;
#endif
		_BX = 1;
		goto done;
	}
	asm	xchg	cx, dx
	asm	jcxz	done
	_AX = _CX;
	_CX--;
	asm	repe	cmpsb
	_CX = _AX;
	asm	jne	again
done:
	POP_DS
#if LDATA
	return (char _es *)(_BX - 1);
#else
	return (char *)(_BX - 1);
#endif
}
