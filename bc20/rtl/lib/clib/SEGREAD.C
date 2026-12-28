/* opts: -B -Tm2 -O -Z */
/* SEGREAD.C: segread() */
#include <dos.h>
#include <_asm.h>

/* stores the segment registers in *segp: es, cs, ss, ds */
void segread(struct SREGS *segp)
{
#if LDATA
	asm	mov	bx, es
#endif
	asm	LES_	si, segp
#if LDATA
	asm	mov	es:[si], bx
#else
	asm	mov	[si], es
#endif
#if LCODE
	asm	mov	ax, [bp + 4]		/* the caller's cs: the segment of the return address */
	asm	mov	ES_ [si + S_CS], ax
#else
	asm	mov	ES_ [si + S_CS], cs
#endif
	asm	mov	ES_ [si + S_SS], ss
#ifdef __HUGE__
	asm	mov	ax, [bp - 4]		/* the caller's ds, saved on entry */
	asm	mov	es:[si + S_DS], ax
#else
	asm	mov	ES_ [si + S_DS], ds
#endif
#if LDATA
	asm	mov	es, bx
#endif
}
