/* target: seg053 */
/* td286: seg128 */
/* td286 bc30: seg135 */
/* tdw: seg043_0BF7 */
/* compiler: TC201 */
/* opts: -mm -d */
/* tdw bc30: seg055_163D */
/* td bc30: seg054 */
/* PASREAL.C: Turbo Pascal's Real, six bytes, to long double and back */
#include "LONGDBL.H"

void far pascal realToExtended(pascalReal far *from, extended far *to)
{
	asm les	di, from
	asm mov	dx, word ptr es:[di].exponentByte
	asm sub	bx, bx
	asm or	dl, dl
	asm jne	notZero
	asm mov	si, bx
	asm mov	cx, bx
	asm mov	dx, bx
	asm jmp	short store
notZero:
	asm mov	si, es:[di].middle
	asm mov	cx, es:[di].high
	asm mov	bh, dh
	asm mov	dh, ch
	asm and	dh, 80h
	asm add	dx, EXPONENT_BIAS-REAL_BIAS
	asm or	ch, 80h
store:
	asm les	di, to
	asm cld
	asm sub	ax, ax
	asm stosw
	asm xchg	bx, ax
	asm stosw
	asm xchg	si, ax
	asm stosw
	asm xchg	cx, ax
	asm stosw
	asm xchg	dx, ax
	asm stosw
}

/* rounds the last bit up when the next one is 1.
   bug (read, not run): a number that is too large becomes the lowest one, all bits 1, whatever its sign */
void far pascal extendedToReal(extended far *from, pascalReal far *to)
{
	asm push	ds
	asm lds	si, from
	asm cld
	asm lodsw
	asm lodsw
	asm xchg	bx, ax
	asm lodsw
	asm xchg	cx, ax
	asm lodsw
	asm xchg	dx, ax
	asm lodsw
	asm pop	ds
	asm mov	di, ax
	asm and	ax, EXPONENT_MASK
	asm sub	ax, EXPONENT_BIAS-REAL_BIAS
	asm jbe	zero
	asm or	ah, ah
	asm jne	tooLarge
	asm mov	ah, bh
	asm shl	bl, 1
	asm adc	ah, 0
	asm adc	cx, 0
	asm adc	dx, 0
	asm jae	setSign
	asm inc	al
	asm jne	setSign
tooLarge:
	asm mov	ax, 0FFFFh
	asm jmp	short allTheSame
zero:
	asm sub	ax, ax
allTheSame:
	asm mov	cx, ax
	asm mov	dx, ax
	asm jmp	short store
setSign:
	asm shl	dx, 1
	asm shl	di, 1
	asm rcr	dx, 1
store:
	asm les	di, to
	asm stosw
	asm xchg	cx, ax
	asm stosw
	asm xchg	dx, ax
	asm stosw
}
