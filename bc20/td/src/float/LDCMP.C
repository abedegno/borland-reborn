/* target: seg049 */
/* tdw: seg043_06B6 */
/* td286: seg124 */
/* td286 bc30: seg131 */
/* compiler: TC201 */
/* opts: -mm -d */
/* tdw bc30: seg055_10FC */
/* td bc30: seg050 */
/* LDCMP.C: compare two long doubles.
   BCC.EXE of Borland C++ 2.0 has the same code: LDCMP.ASM in ../bcc/src/float */
#include "LONGDBL.H"

/* -1, 0 or 1 as *a is less than, equal to or greater than *b */
int far pascal compareExtended(extended far *a, extended far *b)
{
	asm push	ds
	asm lds	si, a
	asm les	di, b
	asm mov	ax, [si].signAndExponent
	asm mov	dx, es:[di].signAndExponent
	asm sub	bx, bx
	asm shl	ax, 1
	asm rcr	bl, 1
	asm shl	dx, 1
	asm rcr	bh, 1
	asm mov	cx, ax
#ifdef TD286				/* an older form of the same test: the larger of the two, where the others have both */
	asm cmp	ax, dx
	asm ja	larger
	asm mov	cx, dx
larger:
#else
	asm or	cx, dx
#endif
	asm jcxz	equal
	asm cmp	bl, bh
	asm jg	greater
	asm jl	less
	asm cmp	ax, dx
	asm jb	magLess
	asm ja	magGreater
	asm mov	ax, [si].m3
	asm cmp	ax, es:[di].m3
	asm jne	mantDiffer
	asm mov	ax, [si].m2
	asm cmp	ax, es:[di].m2
	asm jne	mantDiffer
	asm mov	ax, [si].m1
	asm cmp	ax, es:[di].m1
	asm jne	mantDiffer
	asm mov	ax, [si].m0
	asm cmp	ax, es:[di].m0
	asm jne	mantDiffer
equal:
	asm sub	ax, ax
	asm jmp	short setFlags
mantDiffer:
	asm ja	magGreater
magLess:
	asm or	bl, bl
	asm jne	greater
less:
	asm mov	ax, 0FFFFh
	asm jmp	short setFlags
magGreater:
	asm or	bl, bl
	asm jne	less
greater:
	asm mov	ax, 1
setFlags:
	asm or	ax, ax
	asm pop	ds
	return;
}
