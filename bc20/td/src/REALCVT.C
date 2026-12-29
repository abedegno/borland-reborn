/* target: seg001_0842 */
/* tprof: seg001_072D */
/* tprof part: 072D-095D */
/* part: 0842-0A72 */
/* opts: -ms -O -d -Z */
/* REALCVT.C: a floating point number to text, for printf. A part of the library's segment.
   ../../rtl/lib/math/REALCVT.C is the released version. printf jumps to that one through a vector, and it takes the
   digits from __xcvt, which uses the coprocessor or its emulator. This one has the name that VPRINTER.C calls, and takes
   them from the long double library of LDTOTEXT.C, which needs neither. It was compiled in the small model: only so is
   the copying of the structure a near call, and only so does the code go into _TEXT, the library's segment.

   bug: with the f format the zeros behind the last digit that is not one are missing: "%.2f" gives 1 for 100.0, and
   1.5 for 1.5. The same for e: 1e+02.
   bug: e gives one digit less than C asks for ("%.3e" is 1.23e+03 for 1234.0) and nothing at all for 0.0.
   bug: 0 digits with e or g is no limit: "%.0e" is 1.234e+03 for 1234.0.
   Turbo Debugger itself uses only the g format, with more than 0 digits */
#include "LONGDBL.H"

#define F_4BYTE		1		/* TYPE: float */
#define F_8BYTE		6		/* double; any other is long double */
#define MOST_DIGITS	40
#define NO_NUMBER	0x7FFE		/* digitsOf()'s result; SPECIAL is an infinity then */

/* the digits of *VALUE in TO, and the place of the point, as extendedToDigits() has them */
static int near pascal digitsOf(void *value, int digits, int *sign, char *to, int type)
{
	extended x;
	int point;

	if (type == F_4BYTE)
		floatToExtended(value, &x);
	else if (type == F_8BYTE)
		doubleToExtended(value, &x);
	else
		x = *(extended *)value;
	point = extendedToDigits(&x, digits, sign, to);
	/* a float's or a double's infinity comes out as no number, because of the bug in FLTTOLD.C */
	if (point == SPECIAL && (x.m0 != 0 || x.m1 != 0 || x.m2 != 0 || x.m3 != 0x8000))
		point = NO_NUMBER;
	return point;
}

/* trim: for the g format, takes the zeros off the end of the number; then, for every format, the point. BX is its end,
   CX its start, DL the format; BX is the new end */
static void near trim(void)
{
	asm mov	al, 5Fh
	asm and	al, dl
	asm cmp	al, 'G'
	asm jne	point
next:
	asm cmp	byte ptr [bx-1], '0'
	asm jne	point
	asm dec	bx
	asm cmp	bx, cx
	asm ja	next
	asm jmp	short end
point:
	asm cmp	byte ptr [bx-1], '.'
	asm jne	end
	asm dec	bx
end: ;
}

/* *value to text in str, in printf's format e, f or g (or capitals) with that many digits; keepZeros is printf's # flag */
void near pascal __realcvt(void *value, int digits, char *str, char format, char keepZeros, int type)
{
	int sign;
	int made;			/* the digits asked of digitsOf */
	char text[44];

	asm push	es
	asm push	ds
	asm pop	es
	asm mov	ax, digits
	asm cmp	ax, MOST_DIGITS
	asm jbe	digitsFit
	asm mov	ax, MOST_DIGITS
	asm mov	digits, ax
digitsFit:
	asm mov	made, ax
	asm mov	dl, format
	asm and	dl, 0DFh		/* to a capital */
	asm cmp	dl, 'F'
	asm jne	notF
	asm neg	ax			/* counted from the decimal point */
	asm jle	oneMore
	asm sub	ax, ax
	asm mov	digits, ax
	asm jmp	short oneMore
notF:
	asm or	ax, ax
	asm jg	oneMore
	asm mov	ax, 1
	asm jmp	short convert
oneMore:
	asm cmp	dl, 'F'
	asm je	convert
	asm inc	ax			/* one more, for the comparisons below */
	asm inc	word ptr digits
convert:
	asm push	word ptr value
	/* e and g get as many digits as were asked for, not the number in AX: that one more is only in DIGITS */
	asm cmp	ax, 0
	asm jle	asked
	asm mov	ax, made
asked:
	asm push	ax
	asm lea	bx, sign
	asm push	bx
	asm lea	si, text
	asm push	si
	asm mov	ax, type
	asm push	ax
	asm call	near ptr digitsOf
	asm xchg	ax, bx			/* BX = the position of the point */
	asm mov	di, str
	asm cld
	asm cmp	bx, SPECIAL
	asm je	infinite
	asm cmp	bx, NO_NUMBER
	asm je	notANumber
	asm jmp	short number
infinite:
	asm mov	ax, 'I+'
	asm cmp	word ptr sign, 0
	asm jz	storeInf
	asm inc	ax
	asm inc	ax			/* a minus */
storeInf:
	asm stosw
	asm mov	ax, 'FN'
	asm stosw
	asm jmp	end
notANumber:
	asm mov	ax, 'N+'
	asm cmp	word ptr sign, 0
	asm jz	storeNan
	asm inc	ax
	asm inc	ax
storeNan:
	asm stosw
	asm mov	al, 'A'
	asm stosw			/* AH still holds the N */
	asm jmp	end

number:
	asm cmp	byte ptr sign, 0
	asm jz	noSign
	asm mov	al, '-'
	asm stosb
noSign:
	asm mov	dl, format
	asm and	dl, 5Fh
	asm cmp	dl, 'F'
	asm je	fixed
	asm cmp	dl, 'E'
	asm je	exponential
	asm cmp	bx, -3			/* g: an exponent when below 0.0001 */
	asm jl	exponential
	asm cmp	bx, digits		/* or when the digits don't reach the point */
	asm jge	exponential
fixed:
	asm cmp	bx, MOST_DIGITS
	asm jg	exponential
	asm or	bx, bx
	asm jg	wholePart
	asm mov	ax, '.0'
	asm stosw
	asm mov	cx, 1			/* CX = the points written, 1 or 0 */
	asm jz	copy
	asm mov	al, '0'
leading:
	asm stosb
	asm inc	bx
	asm jnz	leading
wholePart:
	asm mov	cx, 0
copy:
	asm lodsb
	asm or	al, al
	asm jz	copied
	asm stosb
	asm dec	bx
	asm jnz	copy
	asm mov	al, '.'
	asm stosb
	asm inc	cx
	asm jmp	copy
copied:					/* extendedToDigits() leaves out the zeros at the end */
	asm mov	ax, digits
	asm add	cx, made
	asm cmp	ax, cx
	asm jbe	padded
	asm cmp	bx, 0
	asm jle	padded
	asm sub	ax, cx
	asm mov	cx, bx			/* zeros up to the point */
	asm mov	bx, ax
	asm mov	al, '0'
	asm rep	stosb
	asm dec	bx
	asm jz	fixedDone
padded:
	asm dec	bx
	asm jz	fixedDone
	asm cmp	byte ptr keepZeros, 0
	asm jne	fixedDone
	asm mov	dl, format
	asm mov	cx, word ptr str
	asm xchg	bx, di
	asm call	near ptr trim
	asm xchg	di, bx
fixedDone:
	asm cmp	di, word ptr str
	asm jne	notEmpty
	asm mov	al, '0'
	asm stosb
notEmpty:
	asm jmp	end

exponential:
	asm lodsw
	asm stosb
	asm mov	al, '.'
	asm or	ah, ah
	asm jz	exponent		/* one digit, no point */
	asm stosb
	asm mov	al, ah
fraction:
	asm stosb
	asm lodsb
	asm or	al, al
	asm jnz	fraction
	asm cmp	byte ptr keepZeros, 0
	asm jne	exponent
	asm mov	dl, format
	asm mov	cx, word ptr str
	asm xchg	bx, di
	asm call	near ptr trim
	asm xchg	di, bx
exponent:
	asm mov	al, 20h			/* an e in the case of the format */
	asm and	al, format
	asm or	al, 'E'
	asm stosb
	asm mov	ax, '-+'
	asm dec	bx
	asm jge	exponentSign
	asm xchg	al, ah
	asm neg	bx
exponentSign:
	asm stosb
	asm xchg	ax, bx
	asm mov	cx, 3030h
	asm cmp	ax, 99
	asm jbe	twoDigits
	asm cmp	ax, 999
	asm jbe	threeDigits
	asm cwd
	asm mov	bx, 1000
	asm div	bx
	asm add	al, cl
	asm stosb
	asm xchg	ax, dx
threeDigits:
	asm mov	bl, 100
	asm div	bl
	asm add	al, cl
	asm stosb
	asm xchg	al, ah
	asm cbw
twoDigits:
	asm mov	bl, 10
	asm div	bl
	asm add	ax, cx
	asm stosw
end:
	asm xor	al, al
	asm stosb
	asm pop	es
}
