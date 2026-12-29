/* target: seg023 */
/* tprof: seg045 */
/* tdw: seg004_0BFC */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -r- -B */
/* opts: -mm -O -d -Z -Y -r- */
/* FARMEM.C: strings, memory and files through far pointers; the keyboard; what to do when DOS has a critical error */
#include <dos.h>
#include "KEYS.H"
#include "CONFIG.H"
#include "TASKS.H"
#include "VECTORS.H"
#include "KEYLOG.H"
#include "PROGRAM.H"
#include "TOOLS.H"

/* variables that the headers declare */
colourSet *secondColours;

#define PIECE		0xFE00		/* bytes that are read or written at a time */
#define KEYBOARD	0x16
#define BIOS_PEEK	1		/* INT 16h: is there a key? */

unsigned criticalSP;		/* the stack pointer in int24Handler() */

/* the order of two strings as strcmp's */
int far pascal farStrcmp(char far *a, char far *b)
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

int far pascal farStrlen(char far *s)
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

/* 0 when they are equal; otherwise the order, of signed bytes */
int far pascal farMemcmp(void far *a, void far *b, int n)
{
	asm {
		push	ds
		push	si
		push	di
		lds	si, a
		les	di, b
		xor	ax, ax
		mov	cx, n
		repe	cmpsb
		je	done
		jg	greater
		dec	ax
		jmp	short done
	}
greater:
	asm inc	ax
done:
	asm pop	di
	asm pop	si
	asm pop	ds
	return _AX;
}

void far pascal farStrcpy(char far *to, char far *from)
{
	farMemmove(to, from, farStrlen(from) + 1);
}

/* The two may overlap. They are in one segment, or do not overlap. */
void far pascal farMemmove(void far *to, void far *from, unsigned n)
{
	char backwards;

#ifdef TDW
	backwards = FP_SEG(from) == FP_SEG(to) && FP_OFF(from) < FP_OFF(to) && FP_OFF(to) - FP_OFF(from) < n;
#else
	if (FP_OFF(from) < FP_OFF(to) && (long)FP_OFF(to) - FP_OFF(from) < n)
		backwards = 1;
	else
		backwards = 0;
#endif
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

void far pascal fillWords(void *to, int value, unsigned n)
{
	asm {
		push	di
		mov	di, to
		mov	ax, ds
		mov	es, ax
		mov	cx, n
		mov	ax, value
		cld
		rep	stosw
		pop	di
	}
}

void far pascal farFillWords(void far *to, int value, unsigned n)
{
	asm {
		push	di
		les	di, to
		mov	cx, n
		mov	ax, value
		cld
		rep	stosw
		pop	di
	}
}

void far pascal farMemset(void far *to, char value, unsigned n)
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
int far pascal farRead(int file, void far *to, long n)
{
#ifdef TDW
	if (n > PIECE)			/* a selector cannot be counted up */
		fatal("READFAR transfer count too large: %ld", n);
	if (readFar(file, to, n) != (unsigned)n)
		return -1;
	return 1;
#else
	unsigned count;

	while (n > 0) {
		count = n < PIECE ? n : PIECE;
		if (readFar(file, to, count) != count)
			return -1;
		n -= PIECE;
		FP_SEG(to) = FP_SEG(to) + PIECE / 16;
	}
	return 1;
#endif
}

static int near pascal writeFar(int file, void far *from, unsigned n)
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
int far pascal farWrite(int file, void far *from, long n)
{
#ifdef TDW
	if (n > PIECE)			/* a selector cannot be counted up */
		fatal("WRITEFAR transfer count too large");
	if (writeFar(file, from, n) != (unsigned)n)
		return -1;
	return 1;
#else
	unsigned count;

	while (n > 0) {
		count = n < PIECE ? n : PIECE;
		if (writeFar(file, from, count) != count)
			return -1;
		n -= PIECE;
		FP_SEG(from) = FP_SEG(from) + PIECE / 16;
	}
	return 1;
#endif
}

#ifndef TDW				/* WINKEYS.C has one */
/* the BIOS's INT 16h, through keyboardHook() when that is in use. With BIOS_PEEK 0 means that there is no key; a key
   whose code is 0 is taken away and the answer is 0 too */
int far biosKey(int function)
{
	asm	mov	ah, byte ptr function
#if !defined(PROFILER) && !defined(INSTALLER)
	if (hookKeyboard) {
		asm	pushf
		keyboardHook();
	} else
#endif
		asm	int	KEYBOARD
	asm	jnz	ready
	if (function == BIOS_PEEK)
		return 0;
ready:
	if (function == BIOS_PEEK && _AX == 0)
		biosKey(0);			/* the answer is what this leaves in AX */
	return _AX;
}

#endif

/* INT 24h: DOS's critical error */
void interrupt int24Handler(unsigned bp, unsigned di, unsigned si, unsigned ds, unsigned es, unsigned dx,
	unsigned cx, unsigned bx, unsigned ax)
{
	criticalSP = _SP;
	ax = askRetry(ax);
}

/* goes back to the caller of the DOS function that had the critical error, with the carry flag set. Like the library's
   hardretn(): the stack of int24Handler() has its registers, DOS's return address and flags, and then the registers
   that DOS has pushed.
   bug (read, not run): RESULT does not arrive: the next instruction needs AX for something else */
void far failDosCall(int result)
{
	bdos(0x54, 0, 0);			/* any function, so that DOS is in order again */
	_AX = result;
	asm {
		mov	ax, DGROUP:criticalSP
		add	ax, 26			/* what is on it up to DOS's AX, and AX */
		mov	sp, ax
		mov	bp, ax
		or	byte ptr [bp + 20], 1	/* carry, in the flags */
		pop	bx
		pop	cx
		pop	dx
		pop	si
		pop	di
		pop	bp
		pop	ds
		pop	es
		cmp	DGROUP:monitorRuns, 0
		jne	withMonitor
		iret
	}
withMonitor:
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
}

#ifndef INSTALLER
/* Windows has no overlays */
void far closeOverlays(void)
{
#ifndef TDW
	overlayFileClose();
#endif
}

void far openOverlays(void)
{
#ifndef TDW
	overlayFileOpen();
#endif
}

#ifndef TDW
/* a sum over the DX words at SI, which is turned left by CL before each word */
static int near sumOfWords(void)
{
	asm	xor	di, di
next:
	asm	rol	di, cl
	asm	lodsw
	asm	xor	di, ax
	asm	dec	dx
	asm	jnz	next
	asm	mov	ax, di
	return _AX;
}

/* two different sums over LENGTH bytes of the program's memory; 0 when there is no memory to do it */
int far pascal codeSums(address *from, int length, int *sum5, int *sum3)
{
	void *block;

	if ((block = newZeroed(length += length % 2)) != 0) {
		readBlock(block, from, length);
		length >>= 1;
		_SI = (unsigned)block;
		_DX = length;
		_CL = 5;
		*sum5 = sumOfWords();
		_SI = (unsigned)block;
		_DX = length;
		_CL = 3;
		*sum3 = sumOfWords();
		dispose(block);
		return 1;
	}
	return 0;
}
#endif
#endif
