/* opts: -mm */
/* VPRINTER.C: __vprinter(), the format interpreter of the printf() family */
#include <_io.h>
/* a floating point number to text (XCVT.C) */
void pascal __realcvt(void *value, int digits, char *text, char format, int alternate, int kind);

/* what a character of the format means */
#define SIGN	0		/* + or a space */
#define ALTERNATE 1
#define STAR	2
#define MINUS	3
#define DOT	4
#define DIGIT	5
#define LONG	6
#define LDOUBLE	7
#define SHORT	8		/* for a floating point number: float */
#define ZERO	9
#define DECIMAL	10
#define OCTAL	11
#define UNSIGNED 12
#define HEX	13
#define POINTER	14
#define FLOAT	15
#define CHAR	16
#define STRING	17
#define COUNT	18
#define OTHER	20
#define PERCENT	21		/* after a flag; treated as OTHER */
#define NEARPTR	22
#define FARPTR	23

static char nullString[] = "(null)";
static char hexDigits[] = { '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F' };

static char class[96] = {
/*	' '	!	"	#	$	%	&	'	*/
	SIGN, OTHER, OTHER, ALTERNATE, OTHER, PERCENT, OTHER, OTHER,
/*	(	)	*	+	,	-	.	/	*/
	OTHER, OTHER, STAR, SIGN, OTHER, MINUS, DOT, OTHER,
/*	0	1	2	3	4	5	6	7	*/
	ZERO, DIGIT, DIGIT, DIGIT, DIGIT, DIGIT, DIGIT, DIGIT,
/*	8	9	:	;	<	=	>	?	*/
	DIGIT, DIGIT, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER,
/*	@	A	B	C	D	E	F	G	*/
	OTHER, OTHER, OTHER, OTHER, OTHER, FLOAT, FARPTR, FLOAT,
/*	H	I	J	K	L	M	N	O	*/
	SHORT, OTHER, OTHER, OTHER, LDOUBLE, OTHER, NEARPTR, OTHER,
/*	P	Q	R	S	T	U	V	W	*/
	OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER,
/*	X	Y	Z	[	\	]	^	_	*/
	HEX, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER,
/*	`	a	b	c	d	e	f	g	*/
	OTHER, OTHER, OTHER, CHAR, DECIMAL, FLOAT, FLOAT, FLOAT,
/*	h	i	j	k	l	m	n	o	*/
	SHORT, DECIMAL, OTHER, OTHER, LONG, OTHER, COUNT, OCTAL,
/*	p	q	r	s	t	u	v	w	*/
	POINTER, OTHER, OTHER, STRING, OTHER, UNSIGNED, OTHER, OTHER,
/*	x	y	z	{	|	}	~	DEL	*/
	HEX, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER
};

/* flags */
#define IS_ALTERNATE 1		/* # */
#define IS_LEFT	2		/* - */
#define NOT_ZERO 4		/* the number is not 0 */
#define ZERO_FILL 8		/* 0 */
#define IS_LONG	10h		/* l */
#define IS_FAR	20h		/* a far pointer */
#define IS_SHORT 80h		/* h */
#define HEX_PREFIX 40h		/* 0x to be written */
#define IS_LDOUBLE 100h		/* L */

#define BUFFER	80
#define NUMBER	48

/* writes a word as 4 hexadecimal digits at es:di */
static void pascal near hexWord(unsigned value)
{
	asm	mov	dx, value
	asm	mov	cx, 0F04h		/* ch: the mask for a digit, cl: how far to shift the high one */
	asm	mov	bx, offset DGROUP:hexDigits
	asm	cld
	asm	mov	al, dh
	asm	shr	al, cl
	asm	xlat
	asm	stosb
	asm	mov	al, dh
	asm	and	al, ch
	asm	xlat
	asm	stosb
	asm	mov	al, dl
	asm	shr	al, cl
	asm	xlat
	asm	stosb
	asm	mov	al, dl
	asm	and	al, ch
	asm	xlat
	asm	stosb
	return;
}

/* writes the arguments args points to on the stack as format says, by calls of putn(s, n, dest), which
 * tells of errors, but nobody looks; the count of characters. Two parts are subroutines
 * inside the function, called by asm; their labels are the assembler's own, for the compiler translates
 * its labels in jumps only. */
int pascal __vprinter(putnfunc putn, void *dest, const char *format, void *args)
{
	int flags;
	char *item;			/* where this item goes in buffer */
	char type;			/* the conversion's letter */
	char isSigned;
	int width, precision;		/* -1: not given */
	char sign;			/* + or a space for numbers that are not negative, or 0 */
	int zeros;			/* leading zeros to be added */
	unsigned itemFormat;		/* this item in format, after the % */
	char number[NUMBER];
	int total;			/* characters written, */
	char room;			/* and left in buffer */
	char buffer[BUFFER];
	int size;			/* of a floating point number in args */
#ifdef TD286L
	int failed;			/* putn() has told of an error */
#endif

	total = 0;
	room = BUFFER;
#ifdef TD286L
	failed = 0;
#endif
	asm	jmp	short begin

/* cx = the length of the string at es:di */
	asm	Length	label	near
	asm	push	di
	asm	mov	cx, -1
	asm	xor	al, al
	asm	repne	scasb
	asm	not	cx
	asm	dec	cx
	asm	pop	di
	asm	retn

/* puts al in the buffer, and writes the buffer.
 * bug (read, not run): jle ought to be jnz. As it is, the buffer is written after every character put here, except
 * after the one that fills it: when 79 characters of text were waiting, room becomes 0 and then
 * negative, and a longer run of padding goes past the end of buffer. */
	asm	PutChar	label	near
	asm	mov	[di], al
	asm	inc	di
	asm	dec	byte ptr room
	asm	jle	putDone

/* writes the buffer; di: its start after that */
	asm	Flush	label	near
	asm	push	bx
	asm	push	cx
	asm	push	dx
	asm	push	es
	asm	lea	ax, buffer
	asm	sub	di, ax
#ifdef TD286L
	if ((*putn)(buffer, _DI, dest) == 0)
		failed = 1;
#else
	(*putn)(buffer, _DI, dest);
#endif
	room = BUFFER;
	asm	add	total, di
	asm	lea	di, buffer
	asm	pop	es
	asm	pop	dx
	asm	pop	cx
	asm	pop	bx
putDone:
	asm	retn

begin:
	asm	push	es
	asm	cld
	asm	lea	di, buffer
	asm	mov	item, di
nextItem:
	asm	mov	di, item
nextText:
	asm	mov	si, format
text:
	asm	lodsb
	asm	or	al, al
	asm	jz	textEnd
	asm	cmp	al, '%'
	asm	je	percent
literal:
	asm	mov	[di], al
	asm	inc	di
	asm	dec	byte ptr room
	asm	jg	text
	asm	call	Flush
	asm	jmp	text
textEnd:
	asm	jmp	atEnd

percent:
	asm	mov	itemFormat, si
	asm	lodsb
	asm	cmp	al, '%'
	asm	je	literal
	asm	mov	item, di
	asm	xor	cx, cx			/* ch: how far the item is: 0 flags, 1 after a 0 flag, 2 width, 3 after a * width, 4 precision, 5 after a size */
	asm	mov	zeros, cx
	asm	mov	flags, cx
	asm	mov	sign, cl
	width = -1;
	precision = -1;
	asm	jmp	short letter
more:
	asm	lodsb
letter:
	asm	xor	ah, ah
	asm	mov	dx, ax			/* dl: the letter */
	asm	mov	bx, ax
	asm	sub	bl, ' '
	asm	cmp	bl, 128 - ' '
	asm	jnb	badLetter
	asm	mov	bl, class[bx]
	switch (_BX) {
badLetter:
		asm	jmp	badItem

	case ALTERNATE:
		asm	cmp	ch, 0
		asm	ja	badLetter
		asm	or	word ptr flags, IS_ALTERNATE
		goto more;
	case MINUS:
		asm	cmp	ch, 0
		asm	ja	badLetter
		asm	or	word ptr flags, IS_LEFT
		goto more;
	case SIGN:
		asm	cmp	ch, 0
		asm	ja	badLetter
		asm	cmp	byte ptr sign, '+'
		asm	je	signDone
		asm	mov	sign, dl
signDone:
		goto more;
	case NEARPTR:
		asm	and	word ptr flags, not IS_FAR
		asm	mov	ch, 5
		goto more;
	case FARPTR:
		asm	or	word ptr flags, IS_FAR
		asm	mov	ch, 5
		goto more;
	case ZERO:
		asm	cmp	ch, 0
		asm	ja	digit
		asm	test	word ptr flags, IS_LEFT
		asm	jnz	toMore
		asm	or	word ptr flags, ZERO_FILL
		asm	mov	ch, 1
		goto more;
badOrder:
		asm	jmp	badItem

	case STAR:
		asm	mov	di, args
		asm	mov	ax, [di]
		asm	add	word ptr args, 2
		asm	cmp	ch, 2
		asm	jnb	starPrecision
		asm	mov	width, ax
		asm	mov	ch, 3
toMore:
		asm	jmp	more
starPrecision:
		asm	cmp	ch, 4
		asm	jne	badOrder
		asm	mov	precision, ax
		asm	inc	ch
		asm	jmp	more
	case DOT:			/* bug (read, not run): without digits the precision should be 0, and is the default */
		asm	cmp	ch, 4
		asm	jnb	badOrder
		asm	mov	ch, 4
		asm	jmp	more
	case DIGIT:
digit:
		asm	xchg	ax, dx
		asm	sub	al, '0'
		asm	cbw
		asm	cmp	ch, 2
		asm	ja	precisionDigit
		asm	mov	ch, 2
		asm	xchg	ax, width
		asm	or	ax, ax
		asm	jl	toMore			/* the first digit: the width was -1 */
		asm	shl	ax, 1
		asm	mov	dx, ax
		asm	shl	ax, 1
		asm	shl	ax, 1
		asm	add	ax, dx
		asm	add	width, ax
		asm	jmp	more
precisionDigit:
		asm	cmp	ch, 4
		asm	jne	badOrder
		asm	xchg	ax, precision
		asm	or	ax, ax
		asm	jl	toMore			/* the first digit: the precision was -1 */
		asm	shl	ax, 1
		asm	mov	dx, ax
		asm	shl	ax, 1
		asm	shl	ax, 1
		asm	add	ax, dx
		asm	add	precision, ax
		asm	jmp	more
	case LONG:
		asm	or	word ptr flags, IS_LONG
		asm	mov	ch, 5
		goto more;
	case LDOUBLE:
		asm	or	word ptr flags, IS_LDOUBLE
		asm	and	word ptr flags, not IS_LONG
		asm	mov	ch, 5
		goto more;
	case SHORT:
		asm	and	word ptr flags, not IS_LONG
		asm	or	word ptr flags, IS_SHORT
		asm	mov	ch, 5
		goto more;

	case OCTAL:				/* bh: the radix, bl: 'a' or 'A', as the letter is */
		asm	mov	bh, 8
		asm	jmp	short noSign
	case UNSIGNED:
		asm	mov	bh, 10
		asm	jmp	short unsign
	case HEX:
		asm	mov	bh, 16
		asm	mov	bl, 'A' - 'X'
		asm	add	bl, dl
noSign:
		asm	mov	byte ptr sign, 0
unsign:
		asm	mov	byte ptr isSigned, 0
		asm	mov	type, dl
		asm	mov	di, args
		asm	mov	ax, [di]
		asm	xor	dx, dx
		asm	jmp	short integer
	case DECIMAL:
		asm	mov	bh, 10
		asm	mov	byte ptr isSigned, 1
		asm	mov	type, dl
		asm	mov	di, args
		asm	mov	ax, [di]
		asm	cwd
integer:
		asm	inc	di
		asm	inc	di
		asm	mov	word ptr format, si
		asm	test	word ptr flags, IS_LONG
		asm	jz	value
		asm	mov	dx, [di]
		asm	inc	di
		asm	inc	di
value:
		asm	mov	args, di
		asm	lea	di, number + 1		/* the first is left for a sign */
		asm	or	ax, ax
		asm	jnz	notZero
		asm	or	dx, dx
		asm	jnz	notZero
		asm	cmp	word ptr precision, 0
		asm	jne	convert
		asm	mov	di, item		/* 0 with precision 0: only the width is filled */
		asm	mov	cx, width
		asm	jcxz	noDigits
		asm	cmp	cx, -1
		asm	je	noDigits
		asm	mov	ax, flags
		asm	and	ax, ZERO_FILL
		asm	jz	spaces
		asm	mov	dl, '0'
		asm	jmp	short fill
spaces:
		asm	mov	dl, ' '
fill:
		asm	mov	al, dl
		asm	call	PutChar
		asm	loop	fill
noDigits:
		asm	jmp	nextText
notZero:
		asm	or	word ptr flags, NOT_ZERO
convert:
		asm	push	dx			/* __longtoa(dx:ax, di, bh, isSigned, bl) */
		asm	push	ax
		asm	push	di
		asm	mov	al, bh
		asm	cbw
		asm	push	ax
		asm	mov	al, isSigned
		asm	push	ax
		asm	push	bx
		asm	call	far ptr __longtoa
		asm	push	ss
		asm	pop	es
		asm	mov	dx, precision
		asm	or	dx, dx
		asm	jg	digits
		asm	jmp	numeric
digits:
		asm	jmp	addZeros

	case POINTER:
		asm	mov	type, dl
		asm	mov	word ptr format, si
		asm	lea	di, number
		asm	mov	bx, args
		asm	push	word ptr [bx]
		asm	inc	bx
		asm	inc	bx
		asm	mov	args, bx
		asm	test	word ptr flags, IS_FAR
		asm	jz	offsetPart
		asm	push	word ptr [bx]
		asm	inc	bx
		asm	inc	bx
		asm	mov	args, bx
		asm	push	ss
		asm	pop	es
		asm	call	hexWord
		asm	mov	al, ':'
		asm	stosb
offsetPart:
		asm	push	ss
		asm	pop	es
		asm	call	hexWord
		asm	mov	byte ptr [di], 0
		asm	mov	byte ptr isSigned, 0
		asm	and	word ptr flags, not NOT_ZERO
		asm	lea	cx, number
		asm	sub	di, cx
		asm	xchg	cx, di
		asm	mov	dx, precision
		asm	cmp	dx, cx
		asm	jg	pointerDone
		asm	mov	dx, cx
pointerDone:
		asm	jmp	numeric

	case CHAR:
		asm	mov	word ptr format, si
		asm	mov	type, dl
		asm	mov	di, args
		asm	mov	ax, [di]
		asm	add	word ptr args, 2
		asm	push	ss
		asm	pop	es
		asm	lea	di, number + 1
		asm	xor	ah, ah
		asm	mov	[di], ax
		asm	mov	cx, 1
		asm	jmp	pad

	case STRING:
		asm	mov	word ptr format, si
		asm	mov	type, dl
		asm	mov	di, args
		asm	test	word ptr flags, IS_FAR
		asm	jnz	farString
		asm	mov	di, [di]
		asm	add	word ptr args, 2
		asm	push	ds
		asm	pop	es
		asm	or	di, di
		asm	jmp	short isNull
farString:
		asm	les	di, [di]
		asm	add	word ptr args, 4
		asm	mov	ax, es
		asm	or	ax, di
isNull:
		asm	jnz	stringLength
		asm	push	ds
		asm	pop	es
		asm	mov	di, offset DGROUP:nullString
stringLength:
		asm	call	Length			/* bug (read, not run): looks for the end even past the precision */
		asm	cmp	cx, precision
		asm	jna	stringDone
		asm	mov	cx, precision
stringDone:
		asm	jmp	pad

	case FLOAT:
		asm	mov	word ptr format, si
		asm	mov	type, dl
		asm	mov	di, args
		asm	mov	cx, precision
		asm	or	cx, cx
		asm	jge	havePrecision
		asm	mov	cx, 6
havePrecision:
		/* __realcvt(args, cx, number + 1, dl, flags & IS_ALTERNATE, 2, 6 or 8) */
		asm	push	di
		asm	push	cx
		asm	lea	bx, number + 1
		asm	push	bx
		asm	push	dx
		asm	mov	ax, IS_ALTERNATE
		asm	and	ax, flags
		asm	push	ax
		asm	mov	ax, flags
		asm	test	ax, IS_SHORT
		asm	jz	notFloat
		asm	mov	ax, 2
		size = 4;
		asm	jmp	short realKind
notFloat:
		asm	test	ax, IS_LDOUBLE
		asm	jz	isDouble
		asm	mov	ax, 8
		size = 10;
		asm	jmp	short realKind
isDouble:
		size = 8;
		asm	mov	ax, 6
realKind:
		asm	push	ax
		asm	call	far ptr __realcvt
		asm	mov	ax, size
		asm	add	word ptr args, ax
		asm	push	ss
		asm	pop	es
		asm	lea	di, number + 1

numeric:					/* es:di: the number's text */
		asm	test	word ptr flags, ZERO_FILL
		asm	jz	putSign
		asm	mov	dx, width
		asm	or	dx, dx
		asm	jle	putSign
addZeros:					/* dx: how many digits there should be */
		asm	call	Length
#ifdef TD286L
		asm	cmp	byte ptr es:[di], '-'
		asm	jne	noMinus
		asm	dec	cx			/* only the digits count */
noMinus:
#endif
		asm	sub	dx, cx
		asm	jle	putSign
		asm	mov	zeros, dx
putSign:
		asm	mov	al, sign
		asm	or	al, al
		asm	jz	numberLength
		asm	cmp	byte ptr es:[di], '-'
		asm	je	numberLength
		asm	sub	word ptr zeros, 1	/* one zero less for the sign, if there are any */
		asm	adc	word ptr zeros, 0
		asm	dec	di
		asm	mov	es:[di], al
numberLength:
		asm	call	Length

pad:						/* es:di: the text, cx: its length */
		asm	mov	si, di
		asm	mov	di, item
		asm	mov	bx, width
		asm	mov	ax, IS_ALTERNATE or NOT_ZERO
		asm	and	ax, flags
		asm	cmp	ax, IS_ALTERNATE or NOT_ZERO
		asm	jne	noPrefix
		asm	mov	ah, type
		asm	cmp	ah, 'o'
		asm	jne	hexPrefix
		asm	cmp	word ptr zeros, 0
		asm	jg	noPrefix
		asm	mov	word ptr zeros, 1
noPrefix:
		asm	jmp	padLeft
hexPrefix:
		asm	cmp	ah, 'x'
		asm	je	isHex
		asm	cmp	ah, 'X'
		asm	jne	padLeft
isHex:
		asm	or	word ptr flags, HEX_PREFIX
		asm	dec	bx
		asm	dec	bx
		asm	sub	word ptr zeros, 2
		asm	jge	padLeft
		asm	mov	word ptr zeros, 0
padLeft:					/* bx: what is left of the width */
		asm	add	cx, zeros
		asm	test	word ptr flags, IS_LEFT
		asm	jnz	prefix
		asm	jmp	short leftCheck
leftSpace:
		asm	mov	al, ' '
		asm	call	PutChar
		asm	dec	bx
leftCheck:
		asm	cmp	bx, cx
		asm	jg	leftSpace
prefix:
		asm	test	word ptr flags, HEX_PREFIX
		asm	jz	putZeros
		asm	mov	al, '0'
		asm	call	PutChar
		asm	mov	al, type
		asm	call	PutChar
putZeros:
		asm	mov	dx, zeros
		asm	or	dx, dx
		asm	jle	putText
		asm	sub	cx, dx
		asm	sub	bx, dx
		asm	mov	al, es:[si]		/* the sign goes before the zeros */
		asm	cmp	al, '-'
		asm	je	signFirst
		asm	cmp	al, ' '
		asm	je	signFirst
		asm	cmp	al, '+'
		asm	jne	zerosNow
signFirst:
		asm	lods	byte ptr es:[si]
		asm	call	PutChar
		asm	dec	cx
		asm	dec	bx
zerosNow:
		asm	xchg	cx, dx
		asm	jcxz	zerosDone
zero:
		asm	mov	al, '0'
		asm	call	PutChar
		asm	loop	zero
zerosDone:
		asm	xchg	cx, dx
putText:
		asm	jcxz	textDone
		asm	sub	bx, cx
textChar:
		asm	lods	byte ptr es:[si]
		asm	mov	[di], al
		asm	inc	di
		asm	dec	byte ptr room
		asm	jg	textMore
		asm	call	Flush
textMore:
		asm	loop	textChar
textDone:
		asm	or	bx, bx
		asm	jle	padDone
		asm	mov	cx, bx
rightSpace:
		asm	mov	al, ' '
		asm	call	PutChar
		asm	loop	rightSpace
padDone:
		asm	jmp	nextText

	case COUNT:
		asm	mov	word ptr format, si
		asm	mov	di, args
		asm	test	word ptr flags, IS_FAR
		asm	jnz	farCount
		asm	mov	di, [di]
		asm	add	word ptr args, 2
		asm	push	ds
		asm	pop	es
		asm	jmp	short storeCount
farCount:
		asm	les	di, [di]
		asm	add	word ptr args, 4
storeCount:
		asm	mov	ax, BUFFER
		asm	sub	al, byte ptr room
		asm	add	ax, total
		asm	mov	es:[di], ax
		asm	jmp	nextItem

	default:
badItem:					/* writes the rest of format as it is, from this item's % on */
		asm	mov	si, itemFormat
		asm	mov	di, item
		asm	mov	al, '%'
rest:
		asm	call	PutChar
		asm	lodsb
		asm	or	al, al
		asm	jnz	rest
	}
atEnd:
	asm	cmp	byte ptr room, BUFFER
	asm	jge	flushed
	asm	call	Flush
flushed:
	asm	pop	es
#ifdef TD286L
	if (failed)
		return EOF;
	else
		return total;
#else
	return total;
#endif
}
