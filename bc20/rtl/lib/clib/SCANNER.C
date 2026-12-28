/* opts: -B -Tm2 -O -Z */
/* SCANNER.C: _scanner(), the format interpreter of the scanf() family */
#include <stdarg.h>
#include <_clib4.h>

/* reads a floating point number, which stays in the coprocessor or emulator; otherwise as _scantol() */
extern void near _scantod(int near (*get)(void *src), void near (*unget)(int c, void *src), void *src,
	int width, int *countP, int *statusP);
extern long near _scantol(int near (*get)(void *src), void near (*unget)(int c, void *src), void *src,
	int radix, int width, int *countP, int *statusP);
/* stores the number of _scantod() as a float, a double (type 4) or a long double (type 8) */
extern void near _scanrslt(void *result, int type);
/* throws that number away */
extern void near _scanpop(void);

/* what a character of the format means */
#define END	0
#define SPACE	1
#define OTHER	2
#define PERCENT	3
#define STAR	4
#define DIGIT	5
#define CHAR	6
#define DECIMAL	7
#define UNSIGNED 8
#define ANYINT	9
#define FLOAT	10
#define LDOUBLE	11
#define SHORT	12
#define LONG	13
#define OCTAL	14
#define STRING	15
#define SET	16
#define COUNT	17
#define HEX	18
#define POINTER	19
#define NEARPTR	20
#define FARPTR	21

/* bug: ] is SET as [ is, so %] begins a set too */
static unsigned char class[128] = {
	END, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER,
	OTHER, SPACE, SPACE, SPACE, SPACE, SPACE, OTHER, OTHER,
	OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER,
	OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER,
/*	' '	!	"	#	$	%	&	'	*/
	SPACE, OTHER, OTHER, OTHER, OTHER, PERCENT, OTHER, OTHER,
/*	(	)	*	+	,	-	.	/	*/
	OTHER, OTHER, STAR, OTHER, OTHER, OTHER, OTHER, OTHER,
/*	0 to 7, 8, 9, : to ?	*/
	DIGIT, DIGIT, DIGIT, DIGIT, DIGIT, DIGIT, DIGIT, DIGIT,
	DIGIT, DIGIT, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER,
/*	@	A	B	C	D	E	F	G	*/
	OTHER, OTHER, OTHER, OTHER, DECIMAL, FLOAT, FARPTR, FLOAT,
/*	H	I	J	K	L	M	N	O	*/
	SHORT, ANYINT, OTHER, OTHER, LDOUBLE, OTHER, NEARPTR, OCTAL,
/*	P	Q	R	S	T	U	V	W	*/
	OTHER, OTHER, OTHER, OTHER, OTHER, UNSIGNED, OTHER, OTHER,
/*	X	Y	Z	[	\	]	^	_	*/
	HEX, OTHER, OTHER, SET, OTHER, SET, OTHER, OTHER,
/*	`	a	b	c	d	e	f	g	*/
	OTHER, OTHER, OTHER, CHAR, DECIMAL, FLOAT, FLOAT, FLOAT,
/*	h	i	j	k	l	m	n	o	*/
	SHORT, ANYINT, OTHER, OTHER, LONG, OTHER, COUNT, OCTAL,
/*	p	q	r	s	t	u	v	w	*/
	POINTER, OTHER, OTHER, STRING, OTHER, UNSIGNED, OTHER, OTHER,
/*	x	y	z	{	|	}	~	DEL	*/
	HEX, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER, OTHER
};

/* flags */
#define SUPPRESS 1		/* *: read, but do not store */
#define IS_SHORT 2		/* h */
#define IS_LONG	4		/* l, or a capital letter */
#define IS_LDOUBLE 8		/* L */
#define NOT_IN	16		/* [^: the characters that are not in the set */
#define IS_FAR	32		/* the argument is a far pointer */

#if LDATA
#define FORMAT_ES asm mov es, word ptr format + 2
#define LODSB_	lods byte ptr es:[si]
#define ADDRESSES IS_FAR
#else
#define FORMAT_ES
#define LODSB_	lodsb
#define ADDRESSES 0
#endif

/* after a call of nextArg: a near pointer ends the scan in the huge model, where DS is no fixed segment */
#ifdef __HUGE__
#define CHECK_ARG(ok)	asm jnc ok; asm jmp finish; ok:
#else
#define CHECK_ARG(ok)
#endif

/* reads the input get(src) gives, as format says, and stores it where the arguments argp points to
 * say; unget(c, src) takes a character back. The count of items stored, or -1 (EOF) at the input's end
 * before any. Three parts are subroutines inside the function, called by asm; a label that
 * asm calls has to be the assembler's own, for BCC translates its labels in jumps only. */
int near _scanner(int near (*get)(void *src), void near (*unget)(int c, void *src), void *src,
	const char *format, va_list argp)
{
	char flags;
	int stored, used, status, width;
	char set[32];			/* one bit for each character */

	stored = 0;
	used = 0;
	asm	jmp	short begin

/* es:di = the next argument, a pointer */
	asm	nextArg	label	near
	asm	LES_	di, argp
	asm	test	byte ptr flags, IS_FAR
	asm	jz	nearArg
	asm	les	di, ES_ [di]
	asm	add	word ptr argp, 4
#ifdef __HUGE__
	asm	clc
#endif
	asm	ret
nearArg:
#ifdef __HUGE__
	asm	stc
#else
	asm	mov	di, ES_ [di]
	asm	push	ds
	asm	pop	es
	asm	add	word ptr argp, 2
#endif
	asm	ret

begin:
	asm	push	es
	asm	cld
nextItem:
	asm	mov	si, word ptr format
text:
	FORMAT_ES
	asm	LODSB_
	asm	or	al, al
	asm	jz	atEnd
	asm	cmp	al, '%'
	asm	je	percent
literal:					/* a character to be matched; white space takes any amount of it */
	asm	cbw
	asm	xchg	ax, di
	used++;
	get(src);
	asm	or	ax, ax
	asm	jl	textEof
	asm	or	di, di
	asm	js	same
	asm	cmp	byte ptr class[di], SPACE
	asm	jne	same
space:
	asm	xchg	ax, bx
	asm	or	bl, bl
	asm	js	spaceDone
	asm	cmp	byte ptr class[bx], SPACE
	asm	jne	spaceDone
	used++;
	get(src);
	asm	or	ax, ax
	asm	jg	space
textEof:
	asm	jmp	mismatch
spaceDone:
	unget(_BX, src);
	used--;
	asm	jmp	text
same:
	asm	cmp	ax, di
	asm	je	text
	unget(_AX, src);
	used--;
	asm	jmp	finish
atEnd:
	asm	jmp	finish

percent:
	width = -1;
	FORMAT_ES
	flags = ADDRESSES;
more:
	asm	LODSB_
	asm	cbw
	asm	mov	word ptr format, si
	asm	xchg	ax, di
	asm	or	di, di
	asm	jl	badFormat
	asm	mov	bl, class[di]
	asm	xor	bh, bh
	switch (_BX) {
	case PERCENT:
		asm	xchg	ax, di
		asm	jmp	literal
badFormat:
		asm	jmp	finish

	case STAR:
		flags |= SUPPRESS;
		goto more;
	case DIGIT:
		asm	sub	di, '0'
		asm	xchg	di, width
		asm	or	di, di
		asm	jl	more			/* the first digit: the width was -1 */
		asm	mov	ax, 10
		asm	mul	di
		asm	add	width, ax
		asm	jmp	more
	case LDOUBLE:
		flags |= IS_LDOUBLE;
		goto more;
	case LONG:
		flags |= IS_LONG;
		goto more;
	case SHORT:
		flags |= IS_SHORT;
		goto more;
	case NEARPTR:
		flags &= ~IS_FAR;
		goto more;
	case FARPTR:
		flags |= IS_FAR;
		goto more;

	case COUNT:
		asm	mov	ax, used
		asm	sub	dx, dx
		asm	test	byte ptr flags, SUPPRESS
		asm	jz	storeInt
		asm	jmp	more		/* bug: takes what follows %*n for a part of it */

	case OCTAL:
		_SI = 8;
		goto integer;
	case DECIMAL:
	case UNSIGNED:
		_SI = 10;
		goto integer;
	case HEX:
		_SI = 16;
		goto integer;
	case ANYINT:
		_SI = 0;
integer:
		asm	test	di, 20h			/* a capital letter: long */
		asm	jnz	smallLetter
		flags |= IS_LONG;
smallLetter:
		_scantol(get, unget, src, _SI, width & 0x7FFF, &used, &status);
		asm	cmp	word ptr status, 0
		asm	jle	noInt
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	intDone
		stored++;
storeInt:
		asm	call	nextArg
		CHECK_ARG(intArg)
		asm	stosw
		asm	test	byte ptr flags, IS_LONG
		asm	jz	intDone
		asm	xchg	ax, dx
		asm	stosw
intDone:
		asm	jmp	nextItem
noInt:
		asm	jl	intEof
		asm	jmp	finish
intEof:
		asm	jmp	mismatch

	case POINTER:				/* XXXX or XXXX:XXXX */
		asm	call	pointer1
	asm	pointer1	label	near
		asm	jmp	skipSpace
		unget(_AX, src);
		used--;
		width &= 0x7FFF;
		asm	call	pointer2
	asm	pointer2	label	near
		asm	jmp	hexWord
		asm	push	dx
		asm	cmp	al, ':'
		asm	je	segment
		asm	or	ax, ax
		asm	jle	offsetEnd
		unget(_AX, src);
		used--;
offsetEnd:
		asm	pop	dx
#ifdef __HUGE__
		asm	jmp	short nearOnly
#else
		asm	mov	bx, ds
		asm	jmp	short storePointer
#endif
segment:
		asm	call	pointer3
	asm	pointer3	label	near
		asm	jmp	hexWord
		asm	pop	bx
		asm	or	ax, ax
		asm	jle	storePointer
		asm	push	dx
		asm	push	bx
		unget(_AX, src);
		used--;
		asm	pop	bx
		asm	pop	dx
storePointer:
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	pointerDone
		asm	call	nextArg
		CHECK_ARG(pointerArg)
		stored++;
		asm	xchg	ax, dx
		asm	stosw
		asm	test	byte ptr flags, IS_FAR
		asm	jz	pointerDone
		asm	xchg	ax, bx
		asm	stosw
pointerDone:
		asm	jmp	nextItem
#ifdef __HUGE__
nearOnly:
		asm	jmp	finish
#endif
floatEof:
		asm	jmp	mismatch

	case FLOAT:
		_scantod(get, unget, src, 0x7FFF & width, &used, &status);
		asm	cmp	word ptr status, 0
		asm	jle	noFloat
		if (!(flags & SUPPRESS)) {
			asm	call	nextArg
			CHECK_ARG(floatArg)
			stored++;
			_AX = (flags & IS_LONG) ? 4 : (flags & IS_LDOUBLE) ? 8 : 0;
			asm	push	ax
#if LDATA
			asm	push	es
#endif
			asm	push	di
			asm	call	_scanrslt
#if LDATA
			asm	add	sp, 6
#else
			asm	add	sp, 4
#endif
			asm	jmp	nextItem
		}
		_scanpop();
		asm	jmp	nextItem
noFloat:
		_scanpop();			/* the flags stay those of the compare */
		asm	jl	floatEof
		asm	jmp	finish

	case STRING:
		asm	call	string1
	asm	string1	label	near
		asm	jmp	skipSpace
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	stringWidth
		asm	call	nextArg
		CHECK_ARG(stringArg)
		stored++;
stringWidth:
		asm	and	word ptr width, 7FFFh
		asm	jz	stringEnd
stringChar:
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	stringNext
		asm	stosb
stringNext:
		used++;
		asm	push	es
		get(src);
		asm	pop	es
		asm	or	ax, ax
		asm	jle	stringEnd
		asm	or	al, al
		asm	js	stringMore
		asm	xchg	ax, bx
		asm	cmp	byte ptr class[bx], SPACE
		asm	xchg	ax, bx
		asm	jle	stringEnd
stringMore:
		asm	dec	word ptr width
		asm	jg	stringChar
stringEnd:
		asm	push	es
		unget(_AX, src);
		asm	pop	es
		used--;
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	stringDone
		asm	mov	al, 0
		asm	stosb
stringDone:
		asm	jmp	nextItem

	case CHAR:
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	charWidth
		asm	call	nextArg
		CHECK_ARG(charArg)
charWidth:
		asm	mov	si, width
		asm	or	si, si
		asm	jge	charCount
		asm	mov	si, 1
charCount:
		asm	jz	charEnd
charNext:
		used++;
		asm	push	es
		get(src);
		asm	pop	es
		asm	or	ax, ax
		asm	jl	charEof
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	charMore
		asm	stosb
charMore:
		asm	dec	si
		asm	jg	charNext
charEnd:
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	charDone
		stored++;
charDone:
		asm	jmp	nextItem
charEof:
		asm	jmp	mismatch

	case SET:
#if LDATA
		asm	push	es
#endif
		asm	sub	ax, ax
		asm	cld
		asm	push	ss
		asm	pop	es
		asm	lea	di, set
		asm	mov	cx, 16
		asm	rep	stosw
#if LDATA
		asm	pop	es
#endif
		asm	LODSB_
		flags &= ~NOT_IN;
		asm	cmp	al, '^'
		asm	jne	setFirst
		flags |= NOT_IN;
		asm	LODSB_
setFirst:
		asm	mov	ah, 0
setChar:					/* di: the byte of al's bit, ch: the bit, dl: al */
		asm	mov	dl, al
		asm	mov	di, ax
		asm	mov	cl, 3
		asm	shr	di, cl
		asm	mov	cx, 107h
		asm	and	cl, dl
		asm	shl	ch, cl
		asm	or	set[di], ch
setNext:
		asm	LODSB_
		asm	cmp	al, 0
		asm	je	setBad
		asm	cmp	al, ']'
		asm	je	setEnd
		asm	cmp	al, '-'
		asm	jne	setChar
		asm	cmp	dl, ES_ [si]		/* a range, unless it goes down or - is the last */
		asm	ja	setChar
		asm	cmp	byte ptr ES_ [si], ']'
		asm	je	setChar
		asm	LODSB_
		asm	sub	al, dl
		asm	je	setNext
		asm	add	dl, al
setRange:
		asm	rol	ch, 1
		asm	adc	di, 0
		asm	or	set[di], ch
		asm	dec	al
		asm	jnz	setRange
		asm	jmp	setNext
setBad:
		asm	jmp	finish
setEnd:
		asm	mov	word ptr format, si
		width &= 0x7FFF;
		asm	mov	si, width
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	inNext
		asm	call	nextArg
		CHECK_ARG(setArg)
inNext:
		asm	dec	si
		asm	jl	inEnd
		used++;
		asm	push	es
		get(src);
		asm	pop	es
		asm	or	ax, ax
		asm	jl	inEof
		asm	xchg	ax, si			/* ax: the count left, till the test is done */
		asm	mov	bx, si
		asm	mov	cl, 3
		asm	shr	si, cl
		asm	mov	cx, 107h
		asm	and	cl, bl
		asm	shl	ch, cl
		asm	test	set[si], ch
		asm	xchg	ax, si
		asm	xchg	ax, bx
		asm	jz	notInSet
		asm	test	byte ptr flags, NOT_IN
		asm	jz	inStore
		asm	jmp	short inStop
notInSet:
		asm	test	byte ptr flags, NOT_IN
		asm	jz	inStop
inStore:
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	inNext
		asm	stosb
		asm	jmp	inNext
inStop:
		asm	push	es
		unget(_AX, src);
		asm	pop	es
		used--;
		asm	inc	si
		asm	cmp	si, width
		asm	jge	inNone			/* bug: no character matched, but the scan goes on, and %*[ stores a 0 through no pointer */
inEnd:
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	inDone
		stored++;
inNone:
		asm	mov	al, 0
		asm	stosb
inDone:
		asm	jmp	nextItem
inEof:
		asm	inc	si
		asm	cmp	si, width
		asm	jge	mismatch
		asm	test	byte ptr flags, SUPPRESS
		asm	jnz	mismatch
		asm	mov	al, 0
		asm	stosb
		stored++;

	default:
mismatch:					/* the end of the input */
		unget(-1, src);
		asm	cmp	word ptr stored, 1	/* 0 becomes -1 */
		asm	sbb	word ptr stored, 0
	case END:
	case SPACE:
	case OTHER:
finish:
		asm	pop	es
		return stored;
	}

/* called as "call x", "x: jmp skipSpace": returns 3 bytes after x, past the jump */
skipSpace:					/* ax: the first character that is not white space */
	used++;
	get(src);
	asm	or	ax, ax
	asm	jle	spaceEof
	asm	or	al, al
	asm	js	spaceReturn
	asm	xchg	ax, bx
	asm	cmp	byte ptr class[bx], SPACE
	asm	xchg	ax, bx
	asm	je	skipSpace
spaceReturn:
	asm	pop	cx
	asm	add	cx, 3
	asm	jmp	cx
spaceEof:
	asm	jz	spaceReturn
	asm	pop	cx
	asm	jmp	mismatch

/* the same way */
hexWord:					/* dx: a number of up to 4 hexadecimal digits, ax: what follows */
	asm	sub	dx, dx
	asm	mov	cx, 4
hexNext:
	asm	dec	word ptr width
	asm	jl	hexWide
	asm	push	dx
	asm	push	cx
	used++;
	get(src);
	asm	pop	cx
	asm	pop	dx
	asm	or	ax, ax
	asm	jle	hexEnd
	asm	dec	cl
	asm	jl	hexEnd
	asm	mov	ch, al
	asm	sub	ch, '0'
	asm	jb	hexEnd
	asm	cmp	ch, 10
	asm	jb	hexDigit
	asm	sub	ch, 'A' - '0'
	asm	jb	hexEnd
	asm	cmp	ch, 6
	asm	jb	hexLetter
	asm	sub	ch, 'a' - 'A'
	asm	jb	hexEnd
	asm	cmp	ch, 6
	asm	jnb	hexEnd
hexLetter:
	asm	add	ch, 10
hexDigit:
	asm	shl	dx, 1
	asm	shl	dx, 1
	asm	shl	dx, 1
	asm	shl	dx, 1
	asm	add	dl, ch
	asm	jmp	hexNext
hexWide:
	asm	sub	ax, ax
hexEnd:
	asm	cmp	cl, 4			/* 4: the input has ended. bug: a first character that is no digit has
					   been counted too, so %p takes "zz" for the number 0 */
	asm	je	hexNone
	asm	pop	cx
	asm	add	cx, 3
	asm	jmp	cx
hexNone:
	asm	pop	cx
	asm	jmp	mismatch
}
