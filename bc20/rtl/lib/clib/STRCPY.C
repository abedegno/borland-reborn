/* opts: -B -Tm2 -O -Z */
/* STRCPY.C: strcpy() */
#include <string.h>
#include <_clib4.h>

/* copies src with its terminator to dest; returns dest */
char *strcpy(char *dest, const char *src)
{
#if !LDATA
	_ES = _DS;
#endif
	asm	cld
	asm	LES_	di, src
	asm	mov	si, di
	asm	xor	al, al
	asm	mov	cx, -1
	asm	repne	scasb
	asm	not	cx
#if LDATA
	SAVE_DS
	_DS = _ES;
#endif
	asm	LES_	di, dest
	asm	rep	movsb
	RESTORE_DS
	return dest;
}
