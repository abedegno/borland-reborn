/* target: seg052 */
/* tprof: seg052 */
/* td286: seg127 */
/* td286 bc30: seg134 */
/* tdw: seg043_0A2D */
/* compiler: TC201 */
/* opts: -mm -d */
/* tprof bc30: seg060 */
/* tdw bc30: seg055_1473 */
/* tprofw bc30: seg041_1DBD */
/* td bc30: seg053 */
/* LDINT.C: whole numbers to long double, and back.
   BCC.EXE of Borland C++ 2.0 has the same code: I642LD.ASM, LD2I64.ASM,
   LD2LONG.ASM, LD2ULONG.ASM, LONG2LD.ASM and ULONG2LD.ASM in ../bcc/src/float.
   Only the jump to the next instruction at the end of extendedToLong() and extendedToUnsigned() is not there */
#include "LONGDBL.H"

void far pascal int64ToExtended(int64 far *from, extended far *to)
{
	asm push	ds
	asm lds	si, from
	asm mov	ax, [si].i0
	asm mov	bx, [si].i1
	asm mov	cx, [si].i2
	asm mov	dx, [si].i3
	asm pop	ds
	asm mov	di, 0
	asm or	dx, dx
	asm jl	negate
	asm jg	normalize
	asm or	cx, cx
	asm jne	normalize
	asm or	bx, bx
	asm jne	normalize
	asm or	ax, ax
	asm jne	normalize
	asm sub	si, si
	asm jmp	short store
negate:
	asm not	dx
	asm not	cx
	asm not	bx
	asm neg	ax
	asm cmc
	asm adc	bx, 0
	asm adc	cx, 0
	asm adc	dx, 0
	asm mov	di, 1
normalize:
	asm mov	si, 40h
wordShiftLoop:
	asm or	dx, dx
	asm jne	topWordNonzero
	asm xchg	dx, cx
	asm xchg	cx, bx
	asm xchg	ax, bx
	asm sub	si, 10h
	asm jmp	short wordShiftLoop
topWordNonzero:
	asm js	setExponent
bitShiftLoop:
	asm dec	si
	asm add	ax, ax
	asm adc	bx, bx
	asm adc	cx, cx
	asm adc	dx, dx
	asm jns	bitShiftLoop
setExponent:
	asm add	si, EXPONENT_BIAS-1
	asm shl	si, 1
	asm or	si, di
	asm ror	si, 1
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
	asm xchg	ax, si
	asm stosw
}

/* cuts the fraction off; 8000... when *from is too large */
void far pascal extendedToInt64(extended far *from, int64 far *to)
{
	asm push	ds
	asm lds	si, from
	asm mov	di, EXPONENT_MASK
	asm and	di, [si].signAndExponent
	asm sub	di, EXPONENT_BIAS-1
	asm cmp	di, 3Fh
	asm jg	overflow
	asm or	di, di
	asm jge	inRange
	asm sub	dx, dx
	asm jmp	short clearLowWords
overflow:
	asm mov	dx, 8000h
clearLowWords:
	asm sub	ax, ax
	asm mov	bx, ax
	asm mov	cx, ax
	asm jmp	short store
inRange:
	asm mov	dx, [si].m3
	asm mov	cx, [si].m2
	asm mov	bx, [si].m1
	asm mov	ax, [si].m0
	asm sub	di, 30h
	asm ja	shiftBits
shiftWordLoop:
	asm mov	ax, bx
	asm mov	bx, cx
	asm mov	cx, dx
	asm sub	dx, dx
	asm add	di, 10h
	asm jle	shiftWordLoop
	asm and	di, 0Fh
shiftBits:
	asm neg	di
	asm je	applySign
	asm add	di, 10h
shiftBitLoop:
	asm shr	dx, 1
	asm rcr	cx, 1
	asm rcr	bx, 1
	asm rcr	ax, 1
	asm dec	di
	asm jg	shiftBitLoop
applySign:
	asm test	byte ptr [si].signAndExponent+1, 80h
	asm je	store
	asm sub	si, si
	asm not	dx
	asm not	cx
	asm not	bx
	asm neg	ax
	asm cmc
	asm adc	bx, si
	asm adc	cx, si
	asm adc	dx, si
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
	asm sub	di, 8
	asm pop	ds
}

/* 80000000h when *from is too large */
long far pascal extendedToLong(extended far *from)
{
	int64 n;

	extendedToInt64(from, &n);
	asm mov	ax, n.i1
	asm cwd
	asm cmp	dx, n.i2
	asm jne	outOfRange
	asm cmp	dx, n.i3
	asm jne	outOfRange
	asm xchg	ax, dx
	asm mov	ax, n.i0
	asm jmp	short done
outOfRange:
	asm sub	ax, ax
	asm mov	dx, 8000h
done:
	return;
}

/* 0FFFFFFFFh when *from is too large or below 0 */
unsigned long far pascal extendedToUnsigned(extended far *from)
{
	int64 n;

	extendedToInt64(from, &n);
	asm mov	ax, n.i0
	asm mov	dx, n.i1
	asm mov	cx, n.i2
	asm or	cx, n.i3
	asm je	done
	asm mov	ax, 0FFFFh
	asm mov	dx, ax
done:
	return;
}

void far pascal longToExtended(long from, extended far *to)
{
	int64 n;

	asm mov	ax, word ptr from
	asm mov	n.i0, ax
	asm mov	ax, word ptr from+2
	asm mov	n.i1, ax
	asm cwd
	asm mov	n.i2, dx
	asm mov	n.i3, dx
	int64ToExtended(&n, to);
}

void far pascal unsignedToExtended(unsigned long from, extended far *to)
{
	int64 n;

	asm mov	ax, word ptr from
	asm mov	n.i0, ax
	asm mov	ax, word ptr from+2
	asm mov	n.i1, ax
	asm sub	ax, ax
	asm mov	n.i2, ax
	asm mov	n.i3, ax
	int64ToExtended(&n, to);
}
