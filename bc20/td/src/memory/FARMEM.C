/* target: seg023 */
/* tprof: seg045 */
/* td286: seg019 */
/* td286 bc30: seg020 */
/* td286 opts: -r- -TjNOSMART */
/* tdw: seg004_0BFC */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -r- -B */
/* opts: -mm -O -d -Z -Y -r- */
/* opts30: -mm -O -Z -d -r- -B */
/* tprof bc30: seg052 */
/* tdw bc30: seg005_0D64 */
/* tprofw bc30: seg006_0C8E */
/* td bc30: seg023 */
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
#if !defined(TDW) && !defined(BC30)	/* there it is one of TOOLS.C */
colourSet *secondColours;
#endif

#define PIECE		0xFE00		/* bytes that are read or written at a time */
#define KEYBOARD	0x16
#define BIOS_PEEK	1		/* INT 16h: is there a key? */
#ifdef TD286
#define SEGMENT_OF(p)	((unsigned)((long)(p) >> 16))
#else
#define SEGMENT_OF(p)	FP_SEG(p)
#endif

#ifdef TD286
#define criticalSP	criticalSPLevel		/* match: the linker sees this name, which puts it behind secondColours */
#endif
static unsigned criticalSP;		/* the stack pointer in int24Handler() */

/* the order of two strings: -1, 0 or 1. The bytes are compared as signed ones, which strcmp() does not */
int far pascal farStrcmp(char far *a, char far *b)
{
	asm	push	ds
	asm	push	si
	asm	push	di
	asm	lds	si, a
	asm	les	di, b
	asm	xor	ax, ax
	asm	mov	cx, 0FFFFh
	asm	mov	dx, di
	asm	cld
	asm	repne	scasb
	asm	mov	cx, di
	asm	sub	cx, dx
	asm	mov	di, dx
	asm	dec	cx
	asm	repe	cmpsb
	asm	je	atEnd
	asm	jg	greater
less:
	asm	dec	ax
	asm	jmp	short done
greater:
	asm	inc	ax
	asm	jmp	short done
atEnd:
	asm	cmp	[si], al		/* a may go on */
	asm	jne	greater
done:
	asm	pop	di
	asm	pop	si
	asm	pop	ds
	return _AX;
}

int far pascal farStrlen(char far *s)
{
	asm	push	es
	asm	push	di
	asm	les	di, s
	asm	mov	al, 0
	asm	mov	cx, 0FFFFh
	asm	cld
	asm	repne	scasb
	asm	mov	ax, di
	asm	sub	ax, word ptr s
	asm	dec	ax
	asm	pop	di
	asm	pop	es
	return _AX;
}

/* 0 when they are equal; otherwise the order, of signed bytes */
int far pascal farMemcmp(void far *a, void far *b, int n)
{
	asm	push	ds
	asm	push	si
	asm	push	di
	asm	lds	si, a
	asm	les	di, b
	asm	xor	ax, ax
	asm	mov	cx, n
	asm	repe	cmpsb
	asm	je	done
	asm	jg	greater
	asm	dec	ax
	asm	jmp	short done
greater:
	asm	inc	ax
done:
	asm	pop	di
	asm	pop	si
	asm	pop	ds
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

#if defined(TDW) || defined(TD286)
	backwards = SEGMENT_OF(from) == SEGMENT_OF(to) && FP_OFF(from) < FP_OFF(to) && FP_OFF(to) - FP_OFF(from) < n;
#else
#ifdef BC30
	if (FP_OFF(from) < FP_OFF(to) && (char far *)to - (char far *)from < n)
#else
	if (FP_OFF(from) < FP_OFF(to) && (long)FP_OFF(to) - FP_OFF(from) < n)
#endif
		backwards = 1;
	else
		backwards = 0;
#endif
	asm	cld
	asm	push	ds
	asm	push	es
	asm	push	si
	asm	push	di
	asm	lds	si, from
	asm	les	di, to
	asm	mov	cx, n
	asm	cmp	byte ptr backwards, 0
	asm	je	copy
	asm	add	si, cx
	asm	dec	si
	asm	add	di, cx
	asm	dec	di
	asm	std
copy:
	asm	rep	movsb
	asm	cld
	asm	pop	di
	asm	pop	si
	asm	pop	es
	asm	pop	ds
}

void far pascal fillWords(void *to, int value, unsigned n)
{
	asm	push	di
	asm	mov	di, to
	asm	mov	ax, ds
	asm	mov	es, ax
	asm	mov	cx, n
	asm	mov	ax, value
	asm	cld
	asm	rep	stosw
	asm	pop	di
}

void far pascal farFillWords(void far *to, int value, unsigned n)
{
	asm	push	di
	asm	les	di, to
	asm	mov	cx, n
	asm	mov	ax, value
	asm	cld
	asm	rep	stosw
	asm	pop	di
}

void far pascal farMemset(void far *to, char value, unsigned n)
{
	asm	push	di
	asm	les	di, to
	asm	mov	cx, n
	asm	mov	al, value
	asm	cld
	asm	rep	stosb
	asm	pop	di
}

static int near pascal readFar(int file, void far *to, unsigned n)
{
	asm	mov	cx, n
	asm	mov	bx, file
	asm	mov	ah, 3Fh
	asm	push	ds
	asm	lds	dx, to
	asm	int	21h
	asm	pop	ds
	asm	jc	failed
	return _AX;
failed:
	return -1;
}

/* 1, or -1 when there are fewer than N bytes */
int far pascal farRead(int file, void far *to, long n)
{
#if defined(TDW) || defined(TD286)
	if (n > PIECE)			/* a selector cannot be counted up */
		fatal("READFAR transfer count too large: %ld", n);
	if (readFar(file, to, (unsigned)n) != (unsigned)n)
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
	asm	mov	cx, n
	asm	mov	bx, file
	asm	mov	ah, 40h
	asm	push	ds
	asm	lds	dx, from
	asm	int	21h
	asm	pop	ds
	asm	jc	failed
	return _AX;
failed:
	return -1;
}

/* 1, or -1 when not all could be written */
int far pascal farWrite(int file, void far *from, long n)
{
#if defined(TDW) || defined(TD286)
	if (n > PIECE)			/* a selector cannot be counted up */
		fatal("WRITEFAR transfer count too large");
	if (writeFar(file, from, (unsigned)n) != (unsigned)n)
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
#if !defined(PROFILER) && !defined(INSTALLER) && !defined(TD286)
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
#ifdef TD286
	_AX = _SP;
	criticalSP = _AX;
#else
	criticalSP = _SP;
#endif
	ax = askRetry(ax);
}

/* goes back to the caller of the DOS function that had the critical error, with the carry flag set. Like the library's
   hardretn(): the stack of int24Handler() has its registers, DOS's return address and flags, and then the registers
   that DOS has pushed.
   bug (read, not run): RESULT does not arrive: the next instruction needs AX for something else. Only TD286.EXE, which takes
   BP for that, gives it back */
void far failDosCall(int result)
{
	bdos(0x54, 0, 0);			/* any function, so that DOS is in order again */
	_AX = result;
#ifdef TD286
	asm	mov	bp, DGROUP:criticalSP
	asm	add	bp, 26			/* here AX still has RESULT */
	asm	mov	sp, bp
#else
	asm	mov	ax, DGROUP:criticalSP
	asm	add	ax, 26			/* what is on it up to DOS's AX, and AX */
	asm	mov	sp, ax
	asm	mov	bp, ax
#endif
	asm	or	byte ptr [bp + 20], 1	/* carry, in the flags */
	asm	pop	bx
	asm	pop	cx
	asm	pop	dx
	asm	pop	si
	asm	pop	di
	asm	pop	bp
	asm	pop	ds
	asm	pop	es
	asm	cmp	DGROUP:monitorRuns, 0
	asm	jne	withMonitor
	asm	iret
withMonitor:
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
}

#ifndef INSTALLER
/* TDW.EXE and TD286.EXE have no overlays */
void far closeOverlays(void)
{
#if !defined(TDW) && !defined(TD286)
	overlayFileClose();
#endif
}

void far openOverlays(void)
{
#if !defined(TDW) && !defined(TD286)
	overlayFileOpen();
#endif
}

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

	block = newZeroed(length += length % 2);
	if (block) {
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
