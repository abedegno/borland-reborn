/* opts: -B -Tm2 -O -Z */
/* SETJMP.C: setjmp() and longjmp() */
#include <setjmp.h>
#include <_asm.h>

/* [bp]: the caller's bp; [bp + 2]: the return address */

/* stores in jmpb where to come back to; 0 */
int setjmp(jmp_buf jmpb)
{
	asm	pushf
	asm	pop	bx
	asm	mov	dx, es
	asm	mov	cx, di
	asm	LES_	di, jmpb
#if !LDATA
	asm	push	ds
	asm	pop	es
#endif
	asm	cld
	asm	lea	ax, jmpb
	asm	stosw				/* j_sp: as after the return */
	asm	mov	ax, ss
	asm	stosw				/* j_ss */
	asm	xchg	ax, bx
	asm	stosw				/* j_flag */
#if LCODE
	asm	mov	ax, [bp + 4]
#else
	asm	mov	ax, cs
#endif
	asm	stosw				/* j_cs */
	asm	mov	ax, [bp + 2]
	asm	stosw				/* j_ip */
	asm	mov	ax, [bp]
	asm	stosw				/* j_bp */
	asm	xchg	ax, cx
	asm	stosw				/* j_di */
	asm	mov	ax, dx
	asm	stosw				/* j_es */
	asm	xchg	ax, si
	asm	stosw				/* j_si */
#ifdef __HUGE__
	asm	pop	ax			/* the caller's ds, saved on entry */
	asm	push	ax
#else
	asm	mov	ax, ds
#endif
	asm	stosw				/* j_ds */
	asm	mov	es, dx
	return 0;
}

/* goes back to where setjmp() stored jmpb, which returns retval, or 1 for 0 */
void longjmp(jmp_buf jmpb, int retval)
{
	asm	mov	dx, retval
	asm	cmp	dx, 1
	asm	adc	dx, 0
	asm	LDS_	si, jmpb
	asm	cld
#ifdef BC30
	asm	pushf
	asm	pop	bx
#endif
	asm	lodsw
	asm	cli
	asm	mov	ss, [si]
	asm	mov	sp, ax
#ifdef BC30
	asm	push	bx			/* interrupts stay off if they were */
	asm	popf
#else
	asm	sti
#endif
	asm	lodsw
	asm	lodsw				/* the flags, cs and ip for the iret */
	asm	push	ax
	asm	lodsw
	asm	push	ax
	asm	lodsw
	asm	push	ax
	asm	lodsw
	asm	xchg	ax, bp
	asm	lodsw
	asm	xchg	ax, di
	asm	lodsw
	asm	mov	es, ax
	asm	lodsw
	asm	mov	ds, [si]
	asm	xchg	ax, si
	asm	xchg	ax, dx
	asm	iret
}
