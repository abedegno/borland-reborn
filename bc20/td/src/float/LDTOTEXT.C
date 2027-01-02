/* target: seg056 */
/* tprof: seg054 */
/* tdw: seg043_0EAC */
/* td286: seg123 */
/* td286 bc30: seg130 */
/* td286 opts: -TjNOSMART */
/* compiler: TC201 */
/* opts: -mm -d */
/* tprof bc30: seg062 */
/* tdw bc30: seg055_18F2 */
/* tprofw bc30: seg042_008B */
/* td bc30: seg057 */
/* in 3.0: 64 at 1661 */
/* cc in 3.0: TC201 */
/* opts in 3.0: -mm -p */
/* LDTOTEXT.C: a long double to its decimal digits */
#include "LONGDBL.H"

#ifdef IDE				/* the names of these in the compiler's library */
#define scaleByPowerOf10	RTL_LDOUBLE_SCALE_POW10
#define int64ToExtended		RTL_INT64_TO_LDOUBLE
#define multiplyExtended	RTL_LDOUBLE_MUL
extern void far pascal scaleByPowerOf10(int power, extended far *x);
extern void far pascal int64ToExtended(int64 far *from, extended far *to);
extern void far pascal multiplyExtended(extended far *to, extended far *from);
#endif

#define NO_LIMIT	8000h
#define MOST_DIGITS	18
#define LOG_OF_2	4D10h		/* 65536 times the decimal one */
#define NO_NUMBER	7FFEh		/* TD286.EXE's answer for what is no number; in the others __xcvt() finds that out */

static long double tenTo8 = 1e8L;

/* Puts the digits in TO, without a point, without zeros at the end, and returns the place of the point: how many digits
   are before it. Text without digits, and 0, for a 0; without digits, and SPECIAL, for an infinity or no number.
   DIGITS above 0 is how many digits to make, else -DIGITS is how many may follow the point. *sign is 1 for a negative
   number. */
int far pascal extendedToDigits(extended far *from, int digits, int far *sign, char far *to)
{
#ifndef IDE
	int point, limit;		/* LIMIT: no digit where POINT would be this or less */
	unsigned keepSP;
	char far *next;
	extended x;
#else					/* the IDE of 3.0 has them in the other order */
	extended x;
	char far *next;
	unsigned keepSP;
	int limit, point;
#endif

	asm mov	ax, NO_LIMIT
	asm cmp	word ptr digits, 0
	asm jg	limitKnown
	asm mov	ax, MOST_DIGITS
	asm xchg	ax, word ptr digits
limitKnown:
	asm mov	limit, ax
	asm les	di, to
	asm mov	word ptr next, di
	asm mov	word ptr next+2, es
	asm push	ds
	asm lds	si, from
	asm lea	di, x
	asm push	ss
	asm pop	es
	asm cld
	asm mov	cx, 5
	asm rep movsw
	asm pop	ds
	asm mov	ax, x.signAndExponent
	asm sub	cx, cx
	asm shl	ax, 1
	asm rcl	cx, 1
	asm les	di, sign
	asm mov	es:[di], cx
	asm shr	ax, 1
	asm je	zero
	asm cmp	ax, SPECIAL
	asm jb	regular
#ifdef TD286				/* an older form: an infinity is told from what is no number here */
	asm cmp	x.m0, 0
	asm jne	noNumber
	asm cmp	x.m1, 0
	asm jne	noNumber
	asm cmp	x.m2, 0
	asm jne	noNumber
	asm cmp	x.m3, 8000h
	asm je	infinity
noNumber:
	asm mov	dx, NO_NUMBER
	asm jmp	short noDigits
infinity:
#endif
	asm mov	dx, SPECIAL
	asm jmp	short noDigits
zero:
	asm sub	dx, dx
noDigits:
	asm les	di, to
	asm sub	al, al
	asm stosb
	asm mov	ax, dx
#ifdef IDE
done:
#endif
	return;
regular:
	asm sub	ax, EXPONENT_BIAS
	asm cmp	ax, 27
	asm jge	scale
	asm or	ax, ax
	asm jl	scale
	asm mov	word ptr point, 8
	asm jmp	scaled
scale:					/* POINT: about how many digits are before it, from the exponent and the next 7 bits */
	asm mov	dx, LOG_OF_2
	asm imul	dx
	asm xchg	bx, ax
	asm mov	ah, LOG_OF_2 SHR 8
	asm mov	al, byte ptr x.m3+1
	asm shl	al, 1
	asm mul	ah
	asm add	ax, bx
	asm adc	dx, 0
	asm neg	ax
	asm adc	dx, 0
	asm mov	point, dx
	asm cmp	dx, limit
	asm jl	zero
	asm mov	si, 8
	asm sub	si, dx
	asm mov	ax, 4096
	asm cmp	si, ax
	asm jl	lastStep
	asm sub	si, ax
#ifdef TD286				/* there the calls are written in assembler, too */
	asm push	ax
	asm lea	ax, x
	asm push	ss
	asm push	ax
	asm call	far ptr scaleByPowerOf10
lastStep:
	asm push	si
	asm lea	ax, x
	asm push	ss
	asm push	ax
	asm call	far ptr scaleByPowerOf10
#else
	scaleByPowerOf10(_AX, &x);
lastStep:				/* now 8 are, and x fits into 32 bits */
#ifdef IDE
	asm push	si
	asm push	ss
	asm lea	ax, x
	asm push	ax
	asm call	far ptr scaleByPowerOf10
#else
	scaleByPowerOf10(_SI, &x);
#endif
#endif
scaled:
	asm mov	keepSP, sp
nextGroup:				/* the whole part to DX:AX; the rest becomes x again, as a fraction with zeros in front */
	asm mov	cx, 1Eh
	asm sub	cl, byte ptr x.signAndExponent	/* the low byte of the bias is 0FFh, so CX = 31 - the exponent */
	asm sub	bx, bx
	asm mov	si, x.m0
	asm mov	di, x.m1
	asm mov	ax, x.m2
	asm mov	dx, x.m3
	asm cmp	cx, 10h
	asm jb	shiftBits
	asm mov	bx, si
	asm mov	si, di
	asm mov	di, ax
	asm mov	ax, dx
	asm sub	dx, dx
	asm sub	cx, 10h
	asm je	shifted
shiftBits:
	asm push	bp
	asm sub	bp, bp
shiftLoop:
	asm shr	dx, 1
	asm rcr	ax, 1
	asm rcr	di, 1
	asm rcr	si, 1
	asm rcr	bx, 1
	asm rcr	bp, 1
	asm loop	shiftLoop
	asm mov	cx, bp
	asm pop	bp
shifted:
	asm push	di
	asm lea	di, x
	asm push	ss
	asm pop	es
	asm xchg	cx, ax
	asm stosw
	asm xchg	bx, ax
	asm stosw
	asm xchg	si, ax
	asm stosw
	asm pop	ax
	asm stosw
	asm mov	ax, EXPONENT_BIAS-1
	asm stosw
	asm xchg	cx, ax
eightDigits:				/* the eight digits of DX:AX */
	asm mov	bx, point
	asm les	di, next
	asm mov	si, word ptr to
	asm mov	cx, 10000
	asm div	cx
	asm mov	cx, 100*256+10
	asm xchg	dx, ax
	asm div	ch
	asm xchg	dx, ax
	asm div	ch
	asm cmp	al, ch
	asm jb	firstDone
	asm sub	al, ch
	asm inc	bx
	asm push	ax
	asm mov	al, '1'
	asm call	putAnywayA
	asm pop	ax
firstDone:
	asm call	putFour
	asm mov	point, bx
	asm mov	word ptr next, di
#ifdef TD286
	asm lea	ax, x
	asm push	ss
	asm push	ax
	asm cmp	byte ptr x.m3+1, 0
	asm js	nextFour
	asm push	ss
	asm push	ax
	asm push	ss
	asm push	ax
	asm call	far ptr int64ToExtended
	asm sub	word ptr x.signAndExponent, 64
nextFour:
	asm lea	ax, DGROUP:tenTo8
	asm push	ds
	asm push	ax
	asm call	far ptr multiplyExtended
#else
	asm cmp	byte ptr x.m3+1, 0
	asm js	nextFour
	int64ToExtended((int64 far *)&x, &x);
	asm sub	word ptr x.signAndExponent, 64	/* it was a fraction and not a whole number */
nextFour:
	multiplyExtended(&x, (extended *)&tenTo8);
#endif
	asm sub	ax, ax
	asm mov	dx, ax
	asm cmp	word ptr x.signAndExponent, EXPONENT_BIAS
	asm jb	eightDigits
	asm jmp	nextGroup
	/* the digits of DX, then of AX, each a number up to 9999 divided by 100 (CL is 10). Zeros at the start are left out */
	asm putFour	label near
	asm call	putFourOf
	asm xchg	dx, ax
	asm putFourOf	label near
	asm mov	ch, ah
	asm call	putTwo
	asm mov	al, ch
	asm putTwo	label near
	asm cbw
	asm div	cl
	asm add	ax, '00'
	asm call	putDigit
	asm mov	al, ah
	asm putDigit	label near
	asm cmp	al, '0'
	asm jne	putAnyway
	asm cmp	di, si
	asm je	countDown
putAnyway:
	asm putAnywayA	label near
	asm stosb
	asm dec	word ptr digits
	asm jl	enough
countDown:
	asm cmp	bx, limit
	asm jle	enough
	asm dec	bx
	asm retn
noneLeft:
	asm jmp	zero
enough:					/* leaves the calls. One digit too many was made, for the rounding */
	asm mov	sp, keepSP
	asm cmp	di, si
	asm je	noneLeft
	asm dec	di
	asm add	bx, di
	asm sub	bx, si
	asm cmp	byte ptr es:[di], '5'
	asm jae	roundUp
dropZeros:
	asm cmp	di, si
	asm je	noneLeft
	asm dec	di
	asm cmp	byte ptr es:[di], '0'
	asm je	dropZeros
	asm jmp	short end
carry:
	asm dec	di
	asm inc	byte ptr es:[di]
	asm cmp	byte ptr es:[di], '9'
	asm jbe	end
roundUp:
	asm cmp	di, si
	asm jne	carry
	asm mov	byte ptr es:[di], '1'
	asm inc	bx
end:
	asm mov	byte ptr es:[di+1], 0
	asm mov	ax, bx
#ifdef IDE
	asm jmp	done
#else
	return;
#endif
}
