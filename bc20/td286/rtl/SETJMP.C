/* opts: -mm */
/* SETJMP.C: setjmp() and longjmp() */
#include <setjmp.h>

/* stores in jmpb where to come back to, and returns 0. At [bp] is the caller's bp, at [bp + 2] the return address */
int setjmp(jmp_buf jmpb)
{
	asm	push	ds
	asm	pop	es
	asm	mov	dx, es
	asm	mov	cx, di
	asm	mov	di, jmpb
	asm	cld
	asm	lea	ax, jmpb
	asm	stosw				/* j_sp: as after the return */
	asm	mov	ax, ss
	asm	stosw				/* j_ss */
	asm	pushf
	asm	pop	ax
	asm	stosw				/* j_flag */
	asm	mov	ax, [bp + 4]
	asm	stosw				/* j_cs */
	asm	mov	ax, [bp + 2]
	asm	stosw				/* j_ip */
	asm	mov	ax, [bp]
	asm	stosw				/* j_bp */
	asm	mov	ax, cx
	asm	stosw				/* j_di */
	asm	mov	ax, dx
	asm	stosw				/* j_es */
	asm	mov	ax, si
	asm	stosw				/* j_si */
	asm	mov	ax, ds
	asm	stosw				/* j_ds */
	asm	mov	es, dx
	return 0;
}

/* goes back to where setjmp() stored jmpb. setjmp() returns retval there, or 1 for 0 */
void longjmp(jmp_buf jmpb, int retval)
{
	asm	mov	bx, retval
	asm	cmp	bx, 1
	asm	adc	bx, 0
	asm	mov	si, jmpb
	asm	cld
	asm	lodsw
	asm	mov	ss, [si]
	asm	mov	sp, ax
	asm	lodsw
	asm	lodsw				/* the flags, cs and ip for the iret */
	asm	push	ax
	asm	lodsw
	asm	push	ax
	asm	lodsw
	asm	push	ax
	asm	lodsw
	asm	mov	bp, ax
	asm	lodsw
	asm	mov	di, ax
	asm	lodsw
	asm	mov	es, ax
	asm	lodsw
	asm	mov	ds, [si]
	asm	mov	si, ax
	asm	mov	ax, bx
	asm	iret
}
