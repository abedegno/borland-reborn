/* target: new062 */
/* opts: -mm -p -Z -d -y -B */
/* LONGTEXT.C: writes a long number as decimal text.  Only in BCX.OVY, for the debugger's values (SHOWVAL.C); BC.EXE takes the run-time
   library's RTL_LTOA10 for them.  The work is done as in the library's __longtoa. */

#define LOW(n)	word ptr n
#define HIGH(n)	word ptr n + 2

/* writes a number with a base of 2 to 36, and a 0 behind it; nothing but the 0 for another base.  letterA is 'a' or 'A' */
static char far *near pascal numberToText(long number, char far *to, int base, char isSigned, char letterA)
{
	char digits[34];			/* from the last to the first */

	asm	push	es
	asm	les	di, to
	asm	mov	bx, base
	if (_BX > 36) goto finish;
	if (_BL < 2) goto finish;
	asm	mov	ax, LOW(number)
	asm	mov	cx, HIGH(number)
	asm	or	cx, cx
	asm	jge	short positive
	asm	cmp	byte ptr isSigned, 0
	asm	je	short positive
	asm	mov	byte ptr es:[di], '-'
	asm	inc	di
	asm	neg	cx
	asm	neg	ax
	asm	sbb	cx, 0
positive:
	asm	lea	si, digits
	asm	jcxz	oneWord
nextDigit:					/* CX:AX / BX in two divisions */
	asm	xchg	ax, cx
	asm	sub	dx, dx
	asm	div	bx
	asm	xchg	ax, cx
	asm	div	bx
	asm	mov	ss:[si], dl
	asm	inc	si
	asm	jcxz	lowWord
	asm	jmp	short nextDigit
oneWord:
	asm	sub	dx, dx
	asm	div	bx
	asm	mov	ss:[si], dl
	asm	inc	si
lowWord:
	asm	or	ax, ax
	asm	jnz	short oneWord
	asm	lea	cx, digits
	asm	neg	cx
	asm	add	cx, si
	asm	cld
copy:
	asm	dec	si
	asm	mov	al, ss:[si]
	asm	sub	al, 10
	asm	jae	short letter
	asm	add	al, '0' + 10
	asm	jmp	short put
letter:
	asm	add	al, letterA
put:
	asm	stosb
	asm	loop	copy
finish:
	asm	mov	al, 0
	asm	stosb
	asm	pop	es
	return to;
}

char far *far pascal unsignedToText(unsigned long number, char far *to)
{
	return numberToText(number, to, 10, 0, 'a');
}

char far *far pascal longToText(long number, char far *to)
{
	return numberToText(number, to, 10, 1, 'a');
}
