/* target: seg051 */
/* tprof: seg051 */
/* td286: seg126 */
/* td286 bc30: seg133 */
/* tdw: seg043_08F8 */
/* compiler: TC201 */
/* opts: -mm -d */
/* tprof bc30: seg059 */
/* tdw bc30: seg055_133E */
/* tprofw bc30: seg041_1C88 */
/* td bc30: seg052 */
/* FLTTOLD.C: float and double to long double */
#include "LONGDBL.H"

/* bug (read, not run): an infinity gets a mantissa of 0 and not 8000..., so isNaN() of LDARITH.C takes it for no number */
void far pascal floatToExtended(float far *from, extended far *to)
{
	asm cld
	asm les	si, from
	asm mov	ax, es:[si]
	asm mov	dx, es:[si+2]
	asm sub	si, si
	asm shl	dx, 1
	asm rcr	si, 1
	asm sub	bx, bx
	asm add	bl, dh
	asm je	small
	asm cmp	dh, 0FFh
	asm je	special
	asm sub	bx, FLOAT_BIAS
	asm stc
addOne:					/* the carry is the bit before the point */
	asm rcr	dl, 1
store:
	asm mov	dh, dl
	asm mov	dl, ah
	asm mov	ch, al
	asm mov	cl, 0
	asm les	di, to
	asm sub	ax, ax
	asm stosw
	asm stosw
	asm xchg	cx, ax
	asm stosw
	asm xchg	dx, ax
	asm stosw
	asm xchg	bx, ax
	asm add	ax, EXPONENT_BIAS
	asm or	ax, si
	asm stosw
	return;
special:
	asm mov	bx, ax
	asm or	bl, dl
	asm neg	bx
	asm mov	bx, SPECIAL-EXPONENT_BIAS
	asm jmp	addOne
small:
	asm mov	cx, dx
	asm or	cx, ax
	asm je	zero
	asm sub	bx, FLOAT_BIAS
	asm shr	dl, 1
shift:
	asm add	ax, ax
	asm adc	dl, dl
	asm js	store
	asm dec	bx
	asm jmp	shift
zero:
	asm mov	bx, -EXPONENT_BIAS
	asm jmp	store
}

/* bug (read, not run): returns with the direction flag set */
void far pascal doubleToExtended(double far *from, extended far *to)
{
	asm push	ds
	asm lds	si, from
	asm les	di, to
	asm mov	dx, [si+6]
	asm sub	ax, ax
	asm shl	dx, 1
	asm rcr	ax, 1
	asm std
	asm lea	di, [di].signAndExponent
	asm mov	es:[di], ax
	asm mov	cl, 5
	asm shr	dx, cl
	asm je	small
	asm cmp	dx, 7FFh
	asm je	special
	asm mov	bl, 10h
	asm sub	dx, DOUBLE_BIAS
exponentKnown:				/* DX is it, without a bias; BL the bit before the point */
	asm xchg	dx, ax
	asm add	ax, EXPONENT_BIAS
	asm or	ax, es:[di]
	asm stosw
	asm mov	dx, [si+5]		/* from the second byte on: already moved up by 8 bits, and 3 are left to do */
	asm and	dh, 0Fh
	asm or	dh, bl
	asm mov	cx, [si+3]
	asm mov	bx, [si+1]
	asm mov	ah, [si]
	asm mov	al, 0
	asm shl	ax, 1
	asm rcl	bx, 1
	asm rcl	cx, 1
	asm rcl	dx, 1
	asm shl	ax, 1
	asm rcl	bx, 1
	asm rcl	cx, 1
	asm rcl	dx, 1
	asm shl	ax, 1
	asm rcl	bx, 1
	asm rcl	cx, 1
	asm rcl	dx, 1
storeMantissa:
	asm xchg	dx, ax
	asm stosw
	asm xchg	cx, ax
	asm stosw
	asm xchg	bx, ax
	asm stosw
	asm xchg	dx, ax
	asm stosw
	asm pop	ds
	return;
special:
	asm mov	bl, [si+6]
	asm and	bx, 0Fh
	asm or	bx, [si+4]
	asm or	bx, [si+2]
	asm or	bx, [si]
	asm mov	dx, SPECIAL-EXPONENT_BIAS
	asm je	exponentKnown
	asm mov	bl, 10h
	asm jmp	exponentKnown
small:
	asm mov	bl, [si+6]
	asm and	bx, 0Fh
	asm or	bx, [si+4]
	asm or	bx, [si+2]
	asm or	bx, [si]
	asm jne	notZero
	asm mov	dx, -EXPONENT_BIAS
	asm jmp	exponentKnown
notZero:				/* a number below the smallest with a full mantissa */
	asm mov	dx, [si+5]
	asm and	dh, 0Fh
	asm mov	cx, [si+3]
	asm mov	bx, [si+1]
	asm mov	ah, [si]
	asm mov	al, 4
shift:
	asm dec	al
	asm shl	ah, 1
	asm rcl	bx, 1
	asm rcl	cx, 1
	asm adc	dx, dx
	asm jns	shift
	asm push	ax
	asm cbw
	asm add	ax, EXPONENT_BIAS-DOUBLE_BIAS
	asm or	ax, es:[di]
	asm stosw
	asm pop	ax
	asm mov	al, 0
	asm jmp	storeMantissa
}
