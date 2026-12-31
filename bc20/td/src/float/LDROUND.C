/* target: seg050 */
/* tdw: seg043_0728 */
/* td286: seg125 */
/* td286 bc30: seg132 */
/* td286 opts: -Tm5 */
/* compiler: TC201 */
/* opts: -mm -d */
/* tdw bc30: seg055_116E */
/* td bc30: seg051 */
/* LDROUND.C: long doubles to float and double.
   BCC.EXE of Borland C++ 2.0 has the same code: LDRNDFLT.ASM, LD2FLOAT.ASM,
   LDRNDDBL.ASM and LD2DBL.ASM in ../bcc/src/float */
#include "LONGDBL.H"

/* round *x to the precision of a float: to the nearest, and to the even one when it lies halfway */
void far pascal roundToFloat(extended far *x)
{
	asm push	ds
	asm lds	si, x
	asm mov	ax, [si].m2
	asm mov	dx, [si].m3
	asm cmp	word ptr [si].m0, 0
	asm jne	roundUp
	asm cmp	word ptr [si].m1, 0
	asm jne	roundUp
	asm test	al, 7Fh
	asm jne	roundUp
	asm test	ah, 1
	asm je	store
roundUp:
	asm add	al, al
	asm adc	ah, 0
	asm adc	dx, 0
	asm jnc	store
	asm rcr	dx, 1
	asm rcr	ax, 1
	asm inc	word ptr [si].signAndExponent
	asm mov	bx, EXPONENT_MASK
	asm and	bx, [si].signAndExponent
	asm inc	bx
	asm jo	setInfinity
store:
	asm mov	al, 0
	asm sub	bx, bx
	asm mov	[si].m0, bx
	asm mov	[si].m1, bx
	asm mov	[si].m2, ax
	asm mov	[si].m3, dx
	asm pop	ds
	return;
setInfinity:
	asm sub	ax, ax
	asm mov	dx, 8000h
	asm jmp	short store
}

void far pascal extendedToFloat(extended far *from, float far *to)
{
	extended x;

	asm push	ds
	asm lds	si, from
	asm lea	di, x
	asm push	ss
	asm pop	es
	asm mov	cx, 5
	asm cld
	asm rep movsw
	asm pop	ds
	roundToFloat(&x);
	asm mov	bx, x.signAndExponent
	asm mov	cl, 0
	asm shl	bx, 1
	asm rcl	cl, 1
	asm shr	bx, 1
	asm cmp	bx, EXPONENT_MASK
	asm je	infOrNan
	asm add	bx, FLOAT_BIAS-EXPONENT_BIAS
	asm jle	underflowZero
	asm cmp	bx, 0FFh
	asm jge	overflow
	asm mov	bh, byte ptr x.m3+1
	asm mov	ax, x.m2+1
	asm xchg	bh, bl
	asm shl	bl, 1
setSignStore:
	asm shr	cl, 1
	asm rcr	bx, 1
	asm les	di, to
	asm cld
	asm stosw
	asm xchg	ax, bx
	asm stosw
	return;
infOrNan:
	asm mov	bl, byte ptr x.m3+1
	asm shl	bl, 1
	asm mov	bh, 0FFh
	asm sub	ax, ax
	asm jmp	short setSignStore
overflow:
	asm mov	bx, 0FF00h
	asm sub	ax, ax
	asm jmp	short setSignStore
underflowZero:
	asm sub	bx, bx
	asm sub	ax, ax
	asm jmp	short setSignStore
}

/* The same for the precision of a double. The words here begin at the second byte.
   bug (read, not run): SUB BX,BX clears the carry that the ADCs after it should add. When the 13 bits above the cut are all
   1 and the number is rounded up they become 0 and nothing is carried: 1-2^-64 becomes 1-2^-40 and not 1 */
void far pascal roundToDouble(extended far *x)
{
	asm push	ds
	asm lds	si, x
	asm mov	ax, word ptr [si+1]
	asm mov	dh, 3
	asm and	dh, al
	asm or	dh, byte ptr [si]
	asm jne	roundUp
	asm test	al, 8
	asm je	truncate
roundUp:
	asm add	ax, 4
	asm jnc	truncate
	asm sub	bx, bx
	asm adc	word ptr [si+3], bx
	asm adc	word ptr [si+5], bx
	asm adc	byte ptr [si+7], bl
	asm jnc	truncate
	asm inc	word ptr [si].signAndExponent
	asm mov	di, EXPONENT_MASK
	asm and	di, [si].signAndExponent
	asm inc	di
	asm jo	setInfinity
truncate:
	asm and	al, 0F8h
	asm mov	byte ptr [si], 0
	asm mov	word ptr [si+1], ax
done:
	asm pop	ds
	return;
setInfinity:
	asm mov	[si].m0, bx
	asm mov	[si].m1, bx
	asm mov	[si].m2, bx
	asm mov	word ptr [si].m3, 8000h
	asm jmp	short done
}

void far pascal extendedToDouble(extended far *from, double far *to)
{
	extended x;

	asm push	ds
	asm lds	si, from
	asm lea	di, x
	asm push	ss
	asm pop	es
	asm mov	cx, 5
	asm cld
	asm rep movsw
	asm pop	ds
	roundToDouble(&x);
	asm mov	ax, x.m0+1
	asm mov	di, x.m1+1
	asm mov	cx, x.m2+1
	asm mov	dl, byte ptr x.m3+1
	asm mov	bx, x.signAndExponent
	asm and	bx, EXPONENT_MASK
	asm cmp	bx, EXPONENT_MASK
	asm je	infOrNan
	asm add	bx, DOUBLE_BIAS-EXPONENT_BIAS
	asm jle	underflowZero
	asm cmp	bx, 7FFh
	asm jge	overflow
	asm shl	dl, 1
	asm shr	bx, 1
	asm rcr	dl, 1
	asm or	al, bh
	asm mov	dh, bl
	asm mov	bx, di
	asm shr	di, 1
	asm rcr	ax, 1
	asm rcr	dx, 1
	asm rcr	cx, 1
	asm rcr	bx, 1
	asm shr	di, 1
	asm rcr	ax, 1
	asm rcr	dx, 1
	asm rcr	cx, 1
	asm rcr	bx, 1
	asm shl	word ptr x.signAndExponent, 1
	asm adc	al, 0
	asm shr	di, 1
	asm rcr	ax, 1
	asm rcr	dx, 1
	asm rcr	cx, 1
	asm rcr	bx, 1
store:
	asm les	di, to
	asm cld
	asm stosw
	asm xchg	ax, bx
	asm stosw
	asm xchg	ax, cx
	asm stosw
	asm xchg	ax, dx
	asm stosw
	return;
underflowZero:
	asm mov	dx, 0
	asm jmp	short setSignZeroLow
infOrNan:
	asm and	dx, 7Fh
	asm shr	dx, 1
	asm shr	dx, 1
#ifdef TD286				/* match: TD286.EXE's assembler took the long form here, and the short one two lines above */
	asm nosmart
#endif
	asm or	dx, 0FFE0h
#ifdef TD286
	asm smart
#endif
	asm jmp	short setSignZeroLow
overflow:
	asm mov	dx, 0FFE0h
setSignZeroLow:
	asm shl	word ptr x.signAndExponent, 1
	asm rcr	dx, 1
	asm sub	cx, cx
	asm mov	bx, cx
	asm mov	ax, cx
	asm jmp	short store
}
