/* opts: -B -Tm2 -O -Z */
/* STRCHR.C: strchr() */
#include <string.h>
#include <_clib4.h>

/* the first c in s, or NULL; for c 0 the terminator */
char *strchr(const char *s, int c)
{
	asm	cld
	SAVE_DS
	asm	LDS_	si, s
	asm	mov	bl, byte ptr c
	asm	test	si, 1			/* read s by words from an even address */
	asm	jz	pair
	asm	lodsb
	asm	cmp	al, bl
	asm	je	second
	asm	and	al, al
	asm	jz	missing
pair:
	asm	lodsw
	asm	cmp	al, bl
	asm	je	first
	asm	and	al, al
	asm	jz	missing
	asm	cmp	ah, bl
	asm	je	second
	asm	and	ah, ah
	asm	jnz	pair
missing:
	RESTORE_DS
	return NULL;
second:
	asm	inc	si
first:
	asm	lea	ax, [si - 2]
#if LDATA
	asm	mov	dx, ds
	RESTORE_DS
#endif
}
