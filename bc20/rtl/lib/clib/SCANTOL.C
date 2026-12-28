/* opts: -B -Tm2 -O -Z -k- */
/* SCANTOL.C: _scantol(), which reads a number for scanf(), strtol() and atol() */
#include <ctype.h>
#include <_clib4.h>

/* bl: a character, cx: the radix. Gives the digit's value in bx and no carry, or bl as it was and the carry */
static void near Digit(void)
{
	asm	push	bx
	asm	sub	bl, '0'
	asm	jb	bad
	asm	cmp	bl, 9
	asm	jbe	check
	asm	cmp	bl, 'Z' - '0'
	asm	ja	lower
	asm	sub	bl, 'A' - '9' - 1
	asm	jmp	short letter
lower:
	asm	sub	bl, 'a' - '9' - 1
letter:
	asm	cmp	bl, 9
	asm	jbe	bad
check:
	asm	cmp	bl, cl
	asm	jnb	bad
	asm	inc	sp
	asm	inc	sp
	asm	clc
	asm	mov	bh, 0
	asm	jmp	short done
bad:
	asm	pop	bx
	asm	stc
done:	;
}

/* reads a number of at most width characters in radix, or with radix 0 in C's own forms, by get(src);
 * unget(c, src) takes back the character after it. Adds the characters used to *countP; *statusP: 1,
 * 0 no number, -1 the end of the input, 2 too large, when the largest or smallest long is returned */
long near _scantol(int near (*get)(void *src), void near (*unget)(int c, void *src), void *src,
	int radix, int width, int *countP, int *statusP)
{
	char minus;
	int count, status;

	minus = 0;
	count = 0;
	status = 1;
space:
	count++;
	get(src);
	asm	or	ax, ax
	asm	jl	eof
	asm	cbw
	asm	xchg	ax, bx
	asm	test	bl, 80h
	asm	jnz	begin
#ifdef __HUGE__
	asm	mov	ax, seg _ctype
	asm	mov	ds, ax
#endif
	asm	mov	di, offset _ctype + 1
	asm	test	byte ptr [bx + di], _IS_SP
	asm	jnz	space
begin:
	asm	xchg	ax, bx
	asm	dec	word ptr width
	asm	jl	nothing
	asm	cmp	al, '+'
	asm	je	sign
	asm	cmp	al, '-'
	asm	jne	number
	asm	inc	byte ptr minus
sign:
	asm	dec	word ptr width
	asm	jl	nothing
	count++;
	get(src);
	asm	or	ax, ax
	asm	jl	eof
number:
	asm	sub	si, si			/* di:si: the number */
	asm	mov	di, si
	asm	mov	cx, radix
	asm	jcxz	anyradix
	asm	cmp	cx, 36
	asm	ja	nothing
	asm	cmp	cl, 2
	asm	jb	nothing
	asm	cmp	al, '0'
	asm	jne	first
	asm	cmp	cl, 16
	asm	jne	zero
	asm	dec	word ptr width
	asm	jl	wide
	count++;
	get(src);
	asm	cmp	al, 'x'
	asm	je	zero
	asm	cmp	al, 'X'
	asm	je	zero
	asm	jmp	digit
eof:
	status = -1;
	goto unread;
nothing:
	status = 0;
unread:
	unget(_AX, src);
	count--;
	asm	sub	ax, ax
	asm	cwd
	asm	jmp	store
wide:
	asm	jmp	finish
anyradix:					/* 0 octal, 0x hexadecimal, else decimal */
	asm	cmp	al, '0'
	asm	mov	word ptr radix, 10
	asm	jne	first
	asm	dec	word ptr width
	asm	jl	wide
	count++;
	get(src);
	asm	mov	word ptr radix, 8
	asm	cmp	al, 'x'
	asm	je	hex
	asm	cmp	al, 'X'
	asm	jne	digit
hex:
	asm	mov	word ptr radix, 16
zero:
	asm	jmp	short next
first:
	asm	mov	cx, radix
	asm	xchg	ax, bx
	asm	call	Digit
	asm	xchg	ax, bx
	asm	jc	nothing
	asm	xchg	ax, si
	asm	jmp	short next
shortadd:					/* while the number fits in si */
	asm	xchg	ax, si
	asm	mul	word ptr radix
	asm	add	si, ax
	asm	adc	di, dx
	asm	jne	longnext
next:
	asm	dec	word ptr width
	asm	jl	finish
	count++;
	get(src);
digit:
	asm	mov	cx, radix
	asm	xchg	ax, bx
	asm	call	Digit
	asm	xchg	ax, bx
	asm	jnc	shortadd
	asm	jmp	short after
longadd:					/* di:si = di:si * cx + ax */
	asm	xchg	ax, si
	asm	mul	cx
	asm	xchg	ax, di
	asm	xchg	cx, dx
	asm	mul	dx
	asm	add	si, di
	asm	adc	ax, cx
	asm	xchg	ax, di
	asm	adc	dl, dh
	asm	jne	overflow
longnext:
	asm	dec	word ptr width
	asm	jl	finish
	count++;
	get(src);
	asm	mov	cx, radix
	asm	xchg	ax, bx
	asm	call	Digit
	asm	xchg	ax, bx
	asm	jnc	longadd
after:
	unget(_AX, src);
	count--;
finish:
	asm	mov	dx, di
	asm	xchg	ax, si
	asm	cmp	byte ptr minus, 0
	asm	je	store
	asm	neg	dx
	asm	neg	ax
	asm	sbb	dx, 0
store:
	asm	LES_	di, countP
	asm	mov	bx, count
	asm	add	ES_ [di], bx
	asm	LES_	di, statusP
	asm	mov	bx, status
	asm	mov	ES_ [di], bx
	asm	jmp	short done
overflow:					/* 7FFFFFFFh, and one more for a negative number */
	asm	mov	ax, 0FFFFh
	asm	mov	dx, 7FFFh
	asm	add	al, minus
	asm	adc	ah, 0
	asm	adc	dx, 0
	status = 2;
	goto store;
done:	;
}
