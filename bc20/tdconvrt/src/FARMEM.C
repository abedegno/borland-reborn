/* opts: -mm -O -d */
/*
 * Strings, memory, reading and writing through far pointers.
 */
#include <dos.h>
#include "TDCONVRT.H"

#define PIECE	0x7E00		/* bytes that are read or written at a time */

/* the order of two strings as strcmp's */
int farStrcmp(char far *a, char far *b)
{
	asm {
		push	ds
		push	si
		push	di
		lds	si, a
		les	di, b
		xor	ax, ax
		mov	cx, 0FFFFh
		mov	dx, di
		cld
		repne	scasb
		mov	cx, di
		sub	cx, dx
		mov	di, dx
		dec	cx
		repe	cmpsb
		je	atEnd
		jg	greater
	}
less:
	asm dec	ax
	asm jmp	short done
greater:
	asm inc	ax
	asm jmp	short done
atEnd:
	asm cmp	[si], al		/* a may go on */
	asm jne	greater
done:
	asm pop	di
	asm pop	si
	asm pop	ds
	return _AX;
}

/* a string's length, without the 0 at its end */
int farStrlen(char far *s)
{
	asm {
		push	es
		push	di
		les	di, s
		mov	al, 0
		mov	cx, 0FFFFh
		cld
		repne	scasb
		mov	ax, di
		sub	ax, word ptr s
		dec	ax
		pop	di
		pop	es
	}
	return _AX;
}

/* The two may overlap. They are in one segment, or do not overlap. */
void farMemmove(void far *to, void far *from, int n)
{
	char backwards;

	if (FP_OFF(from) < FP_OFF(to) && (long)FP_OFF(to) - FP_OFF(from) < n)
		backwards = 1;
	else
		backwards = 0;
	asm {
		cld
		push	ds
		push	es
		push	si
		push	di
		lds	si, from
		les	di, to
		mov	cx, n
		cmp	byte ptr backwards, 0
		je	copy
		add	si, cx
		dec	si
		add	di, cx
		dec	di
		std
	}
copy:
	asm {
		rep	movsb
		cld
		pop	di
		pop	si
		pop	es
		pop	ds
	}
}

/* as memset(), with the count before the value */
void farMemset(void far *to, unsigned n, char value)
{
	asm {
		push	di
		les	di, to
		mov	cx, n
		mov	al, value
		cld
		rep	stosb
		pop	di
	}
}

/* one read by DOS: the bytes read, or -1 after an error */
static int near pascal readFar(int file, void far *to, unsigned n)
{
	asm {
		mov	cx, n
		mov	bx, file
		mov	ah, 3Fh
		push	ds
		lds	dx, to
		int	21h
		pop	ds
		jc	failed
	}
	return _AX;
failed:
	return -1;
}

/* 1, or -1 when there are fewer than N bytes */
int farRead(register int file, void far *to, long n)
{
	register int count;

	while (n > 0) {
		count = n < PIECE ? n : PIECE;
		if (readFar(file, to, count) != count)
			return -1;
		n -= PIECE;
		FP_SEG(to) += PIECE / 16;
	}
	return 1;
}

/* one write by DOS: the bytes written, or -1 after an error */
int writeFar(int file, void far *from, unsigned n)
{
	asm {
		mov	cx, n
		mov	bx, file
		mov	ah, 40h
		push	ds
		lds	dx, from
		int	21h
		pop	ds
		jc	failed
	}
	return _AX;
failed:
	return -1;
}

/* 1, or -1 when not all could be written */
int farWrite(register int file, void far *from, long n)
{
	register int count;

	while (n > 0) {
		count = n < PIECE ? n : PIECE;
		if (writeFar(file, from, count) != count)
			return -1;
		n -= PIECE;
		FP_SEG(from) += PIECE / 16;
	}
	return 1;
}
