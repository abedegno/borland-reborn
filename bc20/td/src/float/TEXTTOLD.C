/* target: seg055 */
/* tdw: seg043_0D1B */
/* compiler: TC201 */
/* opts: -mm -d */
/* TEXTTOLD.C: decimal text to long double.
   BCC.EXE of Borland C++ 2.0 has a simpler one, RSTRTOD.ASM in ../bcc/src/float: it stops at 64 bits, has no TOP,
   and scales in two steps when the power is below -4096 */
#include "LONGDBL.H"

/* Reads digits with or without a point, and an exponent after E or e, but no sign before it. Returns the number of
   characters that belong to the number.
   Digits are collected in BX:CX:DX:DI and 8 bits above it, the first byte of TOP. Then TOP becomes a
   float: what the bits from 63 up are worth, since int64ToExtended() takes numbers with a sign.
   bug (read, not run): whether one more digit still fits is asked of N, which has no value yet, and not of TOP: from about
   23 digits on the result can be wrong, by what was on the stack */
int far pascal textToExtended(char far *text, extended far *to)
{
	int power, step;		/* STEP is -1 after the point, and is added to POWER for each digit */
	int64 n;
	float top;

	asm push	ds
	asm lds	si, text
	asm cld
	asm xor	di, di
	asm mov	dx, di
	asm mov	cx, di
	asm mov	bx, di
	asm mov	power, di
	asm mov	step, di
	asm mov	word ptr top, di
	asm mov	word ptr top+2, di
nextDigit:
	asm lodsb
	asm cmp	al, '0'
	asm jb	notDigit
	asm cmp	al, '9'
	asm ja	notDigit
	asm sub	al, '0'
	asm cbw
	asm cmp	byte ptr top, 0
	asm jne	maybeFull
	asm or	bx, bx
	asm jne	timesTen
	asm or	cx, cx
	asm jne	timesTen
	asm or	dx, dx
	asm jne	timesTen
	asm xchg	di, ax
	asm mov	dx, 10
	asm mul	dx
addDigit:
	asm add	di, ax
	asm adc	dx, 0
	asm adc	cx, 0
	asm adc	bx, 0
	asm adc	byte ptr top, 0
	asm mov	ax, step
	asm add	power, ax
	asm jmp	nextDigit
maybeFull:
	asm cmp	byte ptr n.i0, 19h
	asm jae	full
timesTen:
	asm push	ax
	asm shl	di, 1
	asm rcl	dx, 1
	asm rcl	cx, 1
	asm rcl	bx, 1
	asm rcl	byte ptr top, 1
	asm push	word ptr top
	asm push	bx
	asm push	cx
	asm push	dx
	asm push	di
	asm shl	di, 1
	asm rcl	dx, 1
	asm rcl	cx, 1
	asm rcl	bx, 1
	asm rcl	byte ptr top, 1
	asm shl	di, 1
	asm rcl	dx, 1
	asm rcl	cx, 1
	asm rcl	bx, 1
	asm rcl	byte ptr top, 1
	asm pop	ax
	asm add	di, ax
	asm pop	ax
	asm adc	dx, ax
	asm pop	ax
	asm adc	cx, ax
	asm pop	ax
	asm adc	bx, ax
	asm pop	ax
	asm adc	byte ptr top, al
	asm pop	ax
	asm jmp	addDigit
notDigit:
	asm cmp	al, '.'
	asm jne	endOfDigits
	asm cmp	word ptr step, 0
	asm jne	endOfDigits
	asm dec	word ptr step
	asm jmp	nextDigit
full:
	asm mov	ax, step
	asm inc	ax
	asm add	power, ax
	asm jmp	nextDigit
endOfDigits:
	asm mov	n.i0, di
	asm mov	n.i1, dx
	asm mov	n.i2, cx
	asm mov	n.i3, bx
	asm mov	di, power
	asm cmp	al, 'E'
	asm je	exponentPart
	asm cmp	al, 'e'
	asm jne	convert
exponentPart:
	asm xor	bx, bx
	asm lodsb
	asm mov	cl, al
	asm cmp	al, '-'
	asm je	nextExponentDigit
	asm cmp	al, '+'
	asm je	nextExponentDigit
exponentDigit:
	asm cmp	al, '0'
	asm jb	endOfExponent
	asm cmp	al, '9'
	asm ja	endOfExponent
	asm cmp	bx, 1000
	asm jae	endOfExponent
	asm sub	al, '0'
	asm cbw
	asm shl	bx, 1
	asm mov	dx, bx
	asm shl	bx, 1
	asm shl	bx, 1
	asm add	bx, dx
	asm add	bx, ax
nextExponentDigit:
	asm lodsb
	asm jmp	exponentDigit
endOfExponent:
	asm cmp	cl, '-'
	asm jne	addExponent
	asm neg	bx
addExponent:
	asm add	di, bx
convert:
	asm pop	ds
	asm mov	ax, word ptr n.i3+1
	asm and	ax, 0FF80h
	asm je	noTop
	asm xor	word ptr n.i3+1, ax
	asm mov	bl, 0C7h
findTop:
	asm dec	bx
	asm shl	ax, 1
	asm jae	findTop
	asm shr	bl, 1
	asm rcr	ax, 1
	asm mov	word ptr top+1, ax
	asm mov	byte ptr top+3, bl
noTop:
	int64ToExtended(&n, to);
	if (((char *)&top)[3]) {
		floatToExtended(&top, (extended far *)&n);	/* its ten bytes reach into TOP, which has been read then */
		scaleByPowerOf10(_DI, to);
		scaleByPowerOf10(_DI, (extended far *)&n);
		addExtended(to, (extended far *)&n);
	} else
		scaleByPowerOf10(_DI, to);
	asm xchg	ax, si
	asm dec	ax
	asm sub	ax, word ptr text
	return;
}
