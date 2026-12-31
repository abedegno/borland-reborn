/* target: seg048 */
/* tprof: seg050 */
/* tdw: seg043_0000 */
/* td286: seg121 */
/* td286 bc30: seg128 */
/* td286 opts: -TjNOSMART */
/* compiler: TC201 */
/* opts: -mm -d */
/* tprof bc30: seg058 */
/* tdw bc30: seg055_0A46 */
/* tprofw bc30: seg041_15D2 */
/* td bc30: seg049 */
/* LDARITH.C: add, subtract, multiply and divide long doubles.
   BCC.EXE of Borland C++ 2.0 has this source in another version: ../bcc/src/float has it as LDUNPACK.ASM, LDISNAN.C and
   LDARITH.ASM. There unpack() and addOrSubtract() are far, a sum is taken for 0 after 64 shifts without a look at the
   upper word, and the last bits of a quotient come from one division less. The rest is the same.
   Compiled with Turbo C 2.01, as all files that begin with LD, and FLTTOLD, TEXTTOLD and PASREAL: see LONGDBL.H */
#include "LONGDBL.H"

/* TD286.EXE has the older version that BCC.EXE has, too (see above): there the two helpers are far, and isNaN() gets a near pointer */
#ifdef TD286
#define HELPER		far
#define CALL_HELPER	far ptr
#define OPERAND_FAR
#else
#define HELPER		near
#define CALL_HELPER	near ptr
#define OPERAND_FAR	far
#endif

/* an operand taken apart */
typedef struct {
	unsigned w0, w1, w2, w3;	/* the mantissa, from the low word up */
	unsigned exponent;
	unsigned sign;			/* 0 or 1 */
} operand;

/* DS:SI is the number, SS:DI where its parts go. Leaves ES = SS.
   match: the operands of MOVS are written out, for the compiler saves SI and DI when it sees their names */
static void HELPER unpack(void)
{
	asm push	ss
	asm pop	es
	asm sub	dx, dx
	asm cld
	asm mov	cx, 4
	asm rep movs	word ptr es:[di], word ptr ds:[si]
	asm lodsw
	asm shl	ax, 1
	asm rcl	dx, 1
	asm shr	ax, 1
	asm stosw
	asm xchg	ax, dx
	asm stosw
}

/* no number, as against an infinity */
static int near pascal isNaN(operand OPERAND_FAR *x)
{
	return x->exponent == SPECIAL && (x->w3 != 0x8000 || x->w0 || x->w1 || x->w2);
}

/* *to + *from, or with SUBTRACT = 1 *to - *from */
static void HELPER pascal addOrSubtract(char subtract, extended far *to, extended far *from)
{
	char count, guard;		/* bits still to shift; the eight bits below the mantissa of the smaller one */
	operand a, b;

	asm push	ds
	asm lds	si, to
	asm lea	di, a
	asm call	CALL_HELPER unpack
	asm lds	si, from
	asm lea	di, b
	asm call	CALL_HELPER unpack
	asm pop	ds
	asm lea	si, a
	asm lea	di, b
	asm mov	al, byte ptr subtract
	asm xor	al, byte ptr b.sign
	asm mov	byte ptr b.sign, al
	asm xor	al, byte ptr a.sign
	asm mov	byte ptr subtract, al
	asm mov	ax, a.exponent
	asm mov	bx, b.exponent
	asm cmp	ax, SPECIAL
	asm jae	infCheck
	asm cmp	bx, SPECIAL
	asm jae	bSpecial
	asm cmp	ax, bx
	asm jae	ordered
	asm mov	cl, byte ptr b.sign
	asm mov	byte ptr a.sign, cl
	asm mov	a.exponent, bx
	asm xchg	ax, bx
	asm xchg	si, di
ordered:				/* SI is the larger one, DI the smaller; the result has the exponent and sign of A */
	asm or	bx, bx
	asm ja	align
	asm jmp	short returnLarger
bSpecial:
	asm mov	si, di
	asm mov	ax, b.exponent
	asm mov	a.exponent, ax
	asm mov	ax, b.sign
	asm mov	a.sign, ax
infCheck:
	asm mov	ax, a.exponent
	asm cmp	ax, b.exponent
	asm jne	returnLarger
	asm mov	ax, a.sign
	asm cmp	ax, b.sign
	asm je	returnLarger
	asm mov	word ptr a.sign, 0
	asm mov	ax, 0
	asm mov	bx, 0
	asm mov	cx, 0
	asm mov	dx, 0C000h
	asm jmp	store
returnLarger:
	asm mov	ax, ss:[si].w0
	asm mov	bx, ss:[si].w1
	asm mov	cx, ss:[si].w2
	asm mov	dx, ss:[si].w3
	asm jmp	store
align:					/* DX:CX:BX:AX and GUARD: the smaller mantissa, moved to the exponent of the larger */
	asm sub	ax, bx
	asm cmp	ax, 40h
	asm jg	returnLarger
	asm mov	byte ptr count, al
	asm mov	ax, ss:[di].w0
	asm mov	bx, ss:[di].w1
	asm mov	cx, ss:[di].w2
	asm mov	dx, ss:[di].w3
	asm mov	byte ptr guard, 0
	asm sub	byte ptr count, 8
	asm jl	shiftBits
shiftByteLoop:
	asm mov	byte ptr guard, al
	asm mov	al, ah
	asm mov	ah, bl
	asm mov	bl, bh
	asm mov	bh, cl
	asm mov	cl, ch
	asm mov	ch, dl
	asm mov	dl, dh
	asm mov	dh, 0
	asm sub	byte ptr count, 8
	asm jge	shiftByteLoop
shiftBits:
	asm and	byte ptr count, 7
	asm je	addOrSub
shiftBitLoop:
	asm shr	dx, 1
	asm rcr	cx, 1
	asm rcr	bx, 1
	asm rcr	ax, 1
	asm rcr	byte ptr guard, 1
	asm dec	byte ptr count
	asm jne	shiftBitLoop
addOrSub:
	asm sub	di, di
	asm cmp	byte ptr subtract, 0
	asm jne	subtract
	asm add	ax, ss:[si].w0
	asm adc	bx, ss:[si].w1
	asm adc	cx, ss:[si].w2
	asm adc	dx, ss:[si].w3
	asm jnc	round
	asm rcr	dx, 1
	asm rcr	cx, 1
	asm rcr	bx, 1
	asm rcr	ax, 1
	asm rcr	byte ptr guard, 1
	asm inc	word ptr a.exponent
	asm jmp	short round
subtract:
	asm xor	byte ptr a.sign, 1
	asm sub	ax, ss:[si].w0
	asm sbb	bx, ss:[si].w1
	asm sbb	cx, ss:[si].w2
	asm sbb	dx, ss:[si].w3
	asm jnc	normalize
	asm xor	byte ptr a.sign, 1
	asm not	dx
	asm not	cx
	asm not	bx
	asm not	ax
	asm neg	byte ptr guard
	asm cmc
	asm adc	ax, di
	asm adc	bx, di
	asm adc	cx, di
	asm adc	dx, di
normalize:
	asm mov	si, 40h
	asm or	dh, dh
	asm js	round
normLoop:
	asm dec	si
	asm je	resultZero
normLoopBody:
	asm shl	byte ptr guard, 1
	asm rcl	ax, 1
	asm rcl	bx, 1
	asm rcl	cx, 1
	asm adc	dx, dx
	asm jns	normLoop
	asm sub	si, 40h
	asm add	a.exponent, si
	asm jmp	round
resultZero:
#ifndef TD286				/* there a sum is taken for 0 after 64 shifts, without a look at the upper word */
	asm or	dx, dx
	asm jne	normLoopBody
#endif
	asm mov	word ptr a.exponent, 0
	asm mov	byte ptr a.sign, 0
	asm jmp	short store
round:
	asm shl	byte ptr guard, 1
	asm adc	ax, di
	asm adc	bx, di
	asm adc	cx, di
	asm adc	dx, di
	asm jnc	checkRange
	asm rcr	dx, 1
	asm inc	word ptr a.exponent
checkRange:
	asm cmp	word ptr a.exponent, SPECIAL
	asm jae	overflow
	asm cmp	word ptr a.exponent, 0
	asm je	underflow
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
	asm mov	ax, a.exponent
	asm shl	ax, 1
	asm or	al, byte ptr a.sign
	asm ror	ax, 1
	asm stosw
	return;
overflow:
	asm mov	word ptr a.exponent, SPECIAL
	asm jmp	short zeroMantissa
underflow:
	asm mov	word ptr a.exponent, 0
zeroMantissa:
	asm sub	ax, ax
	asm mov	bx, ax
	asm mov	cx, ax
	asm mov	dx, ax
	asm jmp	short store
}

void far pascal addExtended(extended far *to, extended far *from)
{
	addOrSubtract(0, to, from);
}

void far pascal subtractExtended(extended far *to, extended far *from)
{
	addOrSubtract(1, to, from);
}

void far pascal multiplyExtended(extended far *to, extended far *from)
{
	operand a, b;

	asm push	ds
	asm lds	si, to
	asm lea	di, a
	asm call	CALL_HELPER unpack
	asm lds	si, from
	asm lea	di, b
	asm call	CALL_HELPER unpack
	asm pop	ds
	asm mov	cl, byte ptr b.sign
	asm xor	byte ptr a.sign, cl
	asm mov	bx, b.exponent
	asm mov	ax, a.exponent
	asm cmp	ax, SPECIAL
	asm jae	aSpecial
	asm cmp	bx, SPECIAL
	asm jae	bSpecial
	asm cmp	ax, bx
	asm jb	sumExponents
	asm xchg	ax, bx
sumExponents:
	asm or	ax, ax
	asm je	resultZero
	asm add	ax, bx
	asm sub	ax, EXPONENT_BIAS-1
	asm jc	resultZero
#ifdef TD286				/* there the exponent is tested before the product is made, and not after it */
	asm cmp	ax, SPECIAL
	asm jb	multiply
#else
	asm jmp	multiply
#endif
overflow:
	asm mov	di, SPECIAL
	asm mov	dx, 8000h
	asm jmp	short clearLow
resultZero:
	asm sub	di, di
	asm mov	dx, 0
clearLow:
	asm sub	ax, ax
	asm mov	bx, ax
	asm mov	cx, ax
	asm jmp	store
aSpecial:
	if (b.exponent == 0 || isNaN(&a))
		goto defaultNan;
	to->signAndExponent &= 0x7FFF;
	if (a.sign & 0xFF)
		to->signAndExponent ^= 0x8000;
	return;
bSpecial:
	if (a.exponent == 0 || isNaN(&b))
		goto defaultNan;
	asm mov	di, SPECIAL
	asm mov	ax, b.w0
	asm mov	bx, b.w1
	asm mov	cx, b.w2
	asm mov	dx, b.w3
	asm jmp	store
defaultNan:
	asm mov	dx, 0C000h
	asm mov	di, SPECIAL
	asm jmp	short clearLow
multiply:
	/* the words are A3..A0 and B3..B0. Of A1:A0 * B1:B0 only the upper half matters, and it is only estimated: as
	   A1:A0 when B1:B0 is at least half of 2^32, as B1:B0 when A1:A0 is, and as their sum less 2^32 when both are.
	   So a product can be wrong by one in the last place, or nearly; sums and quotients are rounded rightly */
	asm mov	a.exponent, ax
	asm sub	di, di
	asm mov	cx, di
	asm mov	si, di
	asm test	byte ptr b.w1+1, 80h
	asm je	testABit31
	asm mov	cx, a.w0
	asm mov	si, a.w1
testABit31:
	asm test	byte ptr a.w1+1, 80h
	asm je	partialProducts
	asm add	cx, b.w0
	asm adc	si, b.w1
	asm adc	di, di
	asm test	byte ptr b.w1+1, 80h
	asm je	partialProducts
	asm dec	di
partialProducts:
	asm sub	bx, bx
	asm mov	ax, b.w0
	asm mul	word ptr a.w2
	asm add	cx, ax
	asm adc	si, dx
	asm adc	di, 0
	asm mov	ax, b.w2
	asm or	ax, ax
	asm je	skipBW2Low
	asm mul	word ptr a.w0
	asm add	cx, ax
	asm adc	si, dx
	asm adc	di, 0
	asm mov	ax, b.w2
	asm mul	word ptr a.w1
	asm add	si, ax
	asm adc	di, dx
	asm adc	bx, 0
skipBW2Low:
	asm mov	ax, b.w0
	asm mul	word ptr a.w3
	asm add	si, ax
	asm adc	di, dx
	asm adc	bx, 0
	asm mov	ax, b.w1
	asm mul	word ptr a.w2
	asm add	si, ax
	asm adc	di, dx
	asm adc	bx, 0
	asm mov	ax, b.w3
	asm or	ax, ax
	asm je	highColumns
	asm mul	word ptr a.w0
	asm add	si, ax
	asm adc	di, dx
	asm adc	bx, 0
highColumns:				/* the lowest word goes on the stack, for the rounding */
	asm sub	cx, cx
	asm push	si
	asm mov	si, cx
	asm mov	ax, b.w1
	asm mul	word ptr a.w3
	asm add	di, ax
	asm adc	bx, dx
	asm adc	cx, 0
	asm mov	ax, b.w2
	asm or	ax, ax
	asm je	skipBW2High
	asm mul	word ptr a.w2
	asm add	di, ax
	asm adc	bx, dx
	asm adc	cx, 0
	asm mov	ax, b.w2
	asm mul	word ptr a.w3
	asm add	bx, ax
	asm adc	cx, dx
	asm adc	si, 0
skipBW2High:
	asm mov	ax, b.w3
	asm or	ax, ax
	asm je	normalize
	asm mul	word ptr a.w1
	asm add	di, ax
	asm adc	bx, dx
	asm adc	cx, 0
	asm adc	si, 0
	asm mov	ax, b.w3
	asm mul	word ptr a.w2
	asm add	bx, ax
	asm adc	cx, dx
	asm adc	si, 0
	asm mov	ax, b.w3
	asm mul	word ptr a.w3
	asm add	cx, ax
	asm adc	si, dx
normalize:
	asm mov	dx, si
	asm xchg	ax, di
	asm pop	si
	asm mov	di, a.exponent
	asm or	dx, dx
	asm js	round
	asm dec	di
	asm shl	si, 1
	asm rcl	ax, 1
	asm rcl	bx, 1
	asm rcl	cx, 1
	asm rcl	dx, 1
round:
	asm shl	si, 1
	asm adc	ax, 0
	asm adc	bx, 0
	asm adc	cx, 0
	asm adc	dx, 0
	asm jnc	checkOverflow
	asm rcr	dx, 1
	asm inc	di
checkOverflow:
#ifndef TD286
	asm cmp	di, SPECIAL
	asm jb	store
	asm jmp	overflow
#endif
store:
	asm mov	si, di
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
	asm shl	ax, 1
	asm or	al, byte ptr a.sign
	asm ror	ax, 1
	asm stosw
}

void far pascal divideExtended(extended far *to, extended far *from)
{
	operand a, b, q;		/* q: the result */
	unsigned rest;
	char unused, top;

	asm mov	word ptr rest, 0
	asm push	ds
	asm lds	si, to
	asm lea	di, a
	asm call	CALL_HELPER unpack
	asm lds	si, from
	asm lea	di, b
	asm call	CALL_HELPER unpack
	asm pop	ds
	asm mov	al, byte ptr a.sign
	asm xor	al, byte ptr b.sign
	asm mov	byte ptr q.sign, al
	asm mov	si, b.exponent
	asm mov	ax, a.exponent
	asm cmp	si, SPECIAL
	asm jae	resultZero
	asm cmp	ax, SPECIAL
	asm jae	returnA
	asm or	si, si
	asm je	infinity
	asm or	ax, ax
	asm je	returnA
	asm add	ax, EXPONENT_BIAS-1
	asm sub	ax, si
	asm jc	resultZero
#ifdef TD286
	asm cmp	ax, SPECIAL
	asm jb	divide
#else
	asm jmp	divide
#endif
infinity:
	asm mov	dx, SPECIAL
	asm mov	si, 8000h
	asm or	ax, ax
	asm jne	clearLow
defaultNan:
	asm mov	dx, SPECIAL
	asm mov	si, 0C000h
	asm jmp	short clearLow
resultZero:
	asm sub	dx, dx
#ifdef TD286
	asm mov	si, 8000h
	asm cmp	ax, SPECIAL
	asm jae	defaultNan
#else
	asm sub	si, si
	asm cmp	ax, SPECIAL
	asm je	defaultNan
#endif
clearLow:
	asm sub	ax, ax
	asm mov	bx, ax
	asm mov	cx, ax
	asm jmp	store
returnA:
	to->signAndExponent &= 0x7FFF;
	if (q.sign & 0xFF)
		to->signAndExponent ^= 0x8000;
	return;
divide:
	/* four times 16 bits of the quotient, each from a division by the top word of B: Q holds what is right so far, TOP
	   its carry, and A with REST below it what remains. The estimate is made too large, so the remainder has the
	   opposite sign each time and the next 16 bits are subtracted, then added, and so on. DH is the bits for rounding */
	asm mov	q.exponent, ax
	asm sub	cx, cx
	asm mov	dx, a.w3
	asm mov	si, b.w3
	asm cmp	si, dx
	asm ja	q1Estimate
	asm sub	dx, si
	asm inc	cx
q1Estimate:
	asm mov	ax, a.w2
	asm div	si
	asm adc	ax, 1
	asm adc	cl, ch
	asm mov	byte ptr top, cl
	asm mov	q.w3, ax
	asm push	ax
	asm mov	ax, b.w0
	asm mov	bx, b.w1
	asm jcxz	q1Mulsub
	asm mov	dx, b.w2
q1SubLoop:
	asm sub	a.w0, ax
	asm sbb	a.w1, bx
	asm sbb	a.w2, dx
	asm sbb	a.w3, si
	asm loop	q1SubLoop
q1Mulsub:
	asm pop	si
	asm mul	si
	asm mov	rest, ax
	asm xchg	ax, dx
	asm xchg	ax, bx
	asm mul	si
	asm add	bx, ax
	asm adc	cx, dx
	asm mov	ax, b.w2
	asm mul	si
	asm add	cx, ax
	asm adc	dx, 0
	asm xchg	ax, dx
	asm xchg	ax, si
	asm mul	word ptr b.w3
	asm add	ax, si
	asm adc	dx, 0
	asm sub	bx, a.w0
	asm sbb	cx, a.w1
	asm sbb	ax, a.w2
	asm sbb	dx, a.w3
	asm mov	a.w0, bx
	asm mov	a.w1, cx
	asm mov	a.w2, ax
	asm mov	si, b.w3
	asm div	si
	asm xchg	ax, cx
	asm div	si
	asm sub	dx, dx
	asm stc
	asm adc	ax, dx
	asm adc	cx, dx
	asm sub	dx, ax
	asm mov	q.w2, dx
	asm sbb	q.w3, cx
	asm sbb	byte ptr top, 0
	asm push	ax
	asm mov	ax, b.w0
	asm mov	bx, b.w1
	asm jcxz	q2Mulsub
	asm mov	dx, b.w2
q2SubLoop:
	asm sub	rest, ax
	asm sbb	a.w0, bx
	asm sbb	a.w1, dx
	asm sbb	a.w2, si
	asm loop	q2SubLoop
q2Mulsub:
	asm pop	si
	asm mul	si
	asm xchg	ax, dx
	asm xchg	ax, bx
	asm mul	si
	asm add	bx, ax
	asm adc	cx, dx
	asm mov	ax, b.w2
	asm mul	si
	asm add	cx, ax
	asm adc	dx, 0
	asm xchg	ax, dx
	asm xchg	ax, si
	asm mul	word ptr b.w3
	asm add	ax, si
	asm adc	dx, 0
	asm sub	bx, rest
	asm sbb	cx, a.w0
	asm sbb	ax, a.w1
	asm sbb	dx, a.w2
	asm mov	rest, bx
	asm mov	a.w0, cx
	asm mov	a.w1, ax
	asm mov	si, b.w3
	asm div	si
	asm xchg	ax, cx
	asm div	si
	asm sub	dx, dx
	asm stc
	asm adc	ax, dx
	asm adc	cx, dx
	asm mov	q.w1, ax
	asm add	q.w2, cx
	asm adc	q.w3, dx
	asm adc	byte ptr top, dl
	asm xchg	ax, si
	asm mov	dx, b.w1
	asm xchg	ax, dx
	asm mov	bx, b.w2
	asm jcxz	q3Mulsub
q3SubLoop:
	asm sub	rest, ax
	asm sbb	a.w0, bx
	asm sbb	a.w1, dx
	asm loop	q3SubLoop
q3Mulsub:
	asm mul	si
	asm xchg	ax, dx
	asm xchg	ax, bx
	asm mul	si
	asm add	bx, ax
	asm adc	cx, dx
	asm mov	ax, b.w3
	asm mul	si
	asm add	ax, cx
	asm adc	dx, 0
#ifdef TD286				/* there the last bits of the quotient come from one division less */
	asm sub	bx, rest
	asm sbb	ax, a.w0
	asm sbb	dx, a.w1
	asm mov	rest, bx
	asm mov	a.w0, ax
	asm mov	si, b.w2
	asm add	si, si
	asm mov	si, b.w3
	asm adc	si, 0
	asm jnc	lastDivide
	asm xchg	bx, dx
	asm jmp	short combine
lastDivide:
	asm shl	bx, 1
	asm rcl	ax, 1
	asm rcl	dx, 1
	asm div	si
	asm xchg	ax, bx
	asm div	si
	asm shr	bx, 1
	asm rcr	ax, 1
	asm rcr	dh, 1
combine:
	asm mov	cx, 0FFFFh
	asm mov	si, cx
	asm mov	dl, cl
	asm not	bx
	asm not	ax
	asm neg	dh
	asm cmc
	asm adc	ax, 0
	asm adc	bx, q.w1
	asm adc	cx, q.w2
	asm adc	si, q.w3
	asm adc	dl, byte ptr top
	asm shr	dl, 1
	asm jnc	round
	asm rcr	si, 1
	asm rcr	cx, 1
	asm rcr	bx, 1
	asm rcr	ax, 1
	asm rcr	dh, 1
	asm inc	word ptr q.exponent
#else
	asm mov	cx, bx
	asm sub	cx, rest
	asm sbb	ax, a.w0
	asm sbb	dx, a.w1
	asm mov	rest, cx
	asm mov	a.w0, ax
	asm mov	si, b.w3
	asm div	si
	asm xchg	ax, cx
	asm div	si
	asm sub	dx, dx
	asm stc
	asm adc	ax, dx
	asm adc	cx, dx
	asm sub	dx, ax
	asm mov	q.w0, dx
	asm sbb	q.w1, cx
	asm sbb	word ptr q.w2, 0
	asm sbb	word ptr q.w3, 0
	asm sbb	byte ptr top, 0
	asm xchg	ax, si
	asm mov	bx, b.w2
	asm xchg	ax, bx
	asm jcxz	q4Mulsub
q4SubLoop:
	asm sub	rest, ax
	asm sbb	a.w0, bx
	asm loop	q4SubLoop
q4Mulsub:
	asm mul	si
	asm xchg	ax, dx
	asm xchg	ax, bx
	asm mul	si
	asm add	ax, bx
	asm adc	dx, cx
	asm sub	ax, rest
	asm sbb	dx, a.w0
	asm shl	ax, 1
	asm rcl	dx, 1
	asm div	word ptr b.w3
	asm shr	ax, 1
	asm rcr	dh, 1
	asm sub	bx, bx
	asm mov	cx, bx
	asm mov	dl, bl
	asm mov	si, bx
	asm add	ax, q.w0
	asm adc	bx, q.w1
	asm adc	cx, q.w2
	asm adc	si, q.w3
	asm adc	dl, byte ptr top
	asm je	round
	asm shr	dl, 1
	asm rcr	si, 1
	asm rcr	cx, 1
	asm rcr	bx, 1
	asm rcr	ax, 1
	asm rcr	dh, 1
	asm inc	word ptr q.exponent
#endif
round:
	asm sub	di, di
	asm add	dh, dh
	asm adc	ax, di
	asm adc	bx, di
	asm adc	cx, di
	asm adc	si, di
	asm adc	dl, 0
	asm mov	dx, q.exponent
	asm je	checkOverflow	/* DL is still 0: MOV leaves the flags of ADC alone */
	asm mov	si, 8000h
	asm inc	dx
checkOverflow:
	asm cmp	dx, SPECIAL
	asm jb	checkAgain
	asm jmp	infinity
checkAgain:
#ifndef TD286
	asm cmp	dx, SPECIAL		/* the same test again: always true */
	asm jb	store
	asm jmp	infinity
#endif
store:
	asm les	di, to
	asm cld
	asm stosw
	asm xchg	ax, bx
	asm stosw
	asm xchg	ax, cx
	asm stosw
	asm xchg	ax, si
	asm stosw
	asm xchg	ax, dx
	asm shl	ax, 1
	asm or	al, byte ptr q.sign
	asm ror	ax, 1
	asm stosw
}
