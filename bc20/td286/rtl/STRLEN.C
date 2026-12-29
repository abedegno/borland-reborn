/* opts: -mm */
/* STRLEN.C: strlen() */
#include <string.h>

size_t strlen(const char *s)
{
	asm	push	ds
	asm	pop	es
	asm	cld
	asm	mov	di, s
	asm	xor	al, al
	asm	mov	cx, -1
	asm	repne	scasb
	asm	mov	ax, cx
	asm	not	ax
	asm	dec	ax
	return _AX;
}
