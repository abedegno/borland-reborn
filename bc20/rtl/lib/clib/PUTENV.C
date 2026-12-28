/* opts: -B -Tm2 -O -Z */
/* PUTENV.C: putenv() */
#include <stdlib.h>
#include <string.h>
#include <alloc.h>
#include <dos.h>
#include <_clib4.h>

#define SLOT	(size (char *))

/* puts a copy of name, "variable=value", in the environment; 0, or -1 */
int putenv(const char *name)
{
	char **slot;

	name = strdup(name);
	if (name == NULL)
		goto failed;
	asm	LES_	di, name
#if LDATA
	asm	mov	ax, es
	asm	or	ax, di
#else
	asm	push	ds
	asm	pop	es
	asm	or	di, di
#endif
	asm	jz	failed
	asm	mov	ah, ES_ [di]		/* ah: the first character */
	asm	mov	al, '='
	asm	mov	cx, -1
	asm	cld
	asm	repne	scasb
	asm	not	cx
	asm	dec	cx			/* cx: the length of the variable's name */
	asm	jz	failed
#ifdef __HUGE__
	asm	mov	di, seg environ
	asm	mov	ds, di
#endif
	asm	LES_	di, environ
#if LDATA
	asm	mov	word ptr slot + 2, es
	asm	mov	bx, es
	asm	or	bx, di
#else
	asm	or	di, di
#endif
	asm	mov	word ptr slot, di
	asm	jnz	compare
failed:
	free((void *)name);
	return -1;
next:
	slot++;
	asm	LES_	di, slot
compare:
	asm	LES_	di, ES_ [di]
#if LDATA
	asm	mov	bx, es
	asm	or	bx, di
#else
	asm	or	di, di
#endif
	asm	jz	add
	asm	mov	al, ES_ [di]
	asm	or	al, al
	asm	jz	add
	asm	cmp	ah, al
	asm	jne	next
	asm	mov	bx, cx
	asm	cmp	byte ptr ES_ [bx + di], '='
	asm	jne	next
	PUSH_DS
	asm	LDS_	si, name
	asm	repe	cmpsb
	POP_DS
	asm	xchg	cx, bx
	asm	jne	next
	asm	LES_	di, slot		/* the variable is there: replace it */
	asm	mov	ax, word ptr name
	asm	mov	ES_ [di], ax
#if LDATA
	asm	mov	ax, word ptr name + 2
	asm	mov	ES_ [di + 2], ax
#endif
	asm	jmp	done
add:
	asm	mov	bx, word ptr slot
	asm	sub	bx, word ptr environ
#if LDATA
	asm	add	bx, 4
#else
	asm	add	bx, 2
#endif
	asm	cmp	bx, _envSize		/* bx: the size used, with the null pointer at the end */
	asm	jb	fits
	_BX += 4 * sizeof(char *);
	malloc(_BX);
	asm	mov	di, ax
#if LDATA
	asm	mov	es, dx
	asm	mov	bx, ax
	asm	or	bx, dx
#else
	asm	push	ds
	asm	pop	es
	asm	or	di, di
#endif
	asm	jz	failed
	asm	xchg	cx, _envSize		/* cx: the new size, as malloc()'s argument was dropped into it */
	asm	push	cx
	PUSH_DS
	asm	LDS_	si, environ
	asm	rep	movsb
	POP_DS
	asm	xchg	ax, word ptr environ
#if LDATA
	asm	xchg	dx, word ptr environ + 2
	asm	push	dx
#endif
	asm	push	ax
	asm	call	free
#if LDATA
	asm	add	sp, 4
#else
	asm	add	sp, 2
#endif
	asm	pop	bx			/* the old size */
fits:
	asm	LES_	di, environ
#if LDATA
	asm	mov	ax, word ptr name
	asm	xchg	ax, ES_ [bx + di - 4]
	asm	mov	ES_ [bx + di], ax
	asm	mov	ax, word ptr name + 2
	asm	xchg	ax, ES_ [bx + di - 2]
	asm	mov	ES_ [bx + di + 2], ax
#else
	asm	mov	ax, name
	asm	xchg	ax, [bx + di - 2]
	asm	mov	[bx + di], ax
#endif
done:
	return 0;
}
