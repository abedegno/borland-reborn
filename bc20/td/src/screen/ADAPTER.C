/* target: seg028 */
/* tprof: seg047 */
/* tdw: seg034_0A04 */
/* tdw opts: -mm -2 -O -d -Z -v -Fc -r- -B -Tm2 */
/* td286: seg111 */
/* td286 bc30: seg118 */
/* td286 opts: -r- -Tm5 */
/* opts: -mm -O -d -Z -Y -r- */
/* opts30: -mm -O -Z -d -r- -B */
/* tprof bc30: seg054 */
/* tdw bc30: seg043_0A72 */
/* tprofw bc30: seg037_0FC8 */
/* td bc30: seg028 */
/* ADAPTER.C: what the debugger does with the registers of the video adapters itself, without the BIOS: the font in plane 2 of an
   EGA or VGA, the mode of an MDA, a CGA or a Hercules, and the colours of a VGA */
#include <dos.h>
#include "VIDEO.H"
#ifdef TDW
#include "WINAPI.H"
#include "WINDEBUG.H"

/* the library's functions, not the instructions */
#undef inportb
#undef outportb

/* P, an address of real mode, as one that can be used: some segments have a selector */
#define REACH(p)	MK_FP(selectorIfAny(FP_SEG(p)) ? lowSelector(FP_SEG(p)) : FP_SEG(p), FP_OFF(p))
#endif

#if defined(BC30) && defined(INSTALLER)
#undef inportb
#undef outportb
#endif

#define GRAPHICS_INDEX	0x3CE
#define SEQUENCER_INDEX	0x3C4
#define DAC_READ	0x3C7
#define DAC_WRITE	0x3C8
#define DAC_DATA	0x3C9
#define STATUS		0x3DA		/* reading it makes the attribute controller expect an index */
#define ATTRIBUTE	0xC0		/* the low byte of 3C0h: the attribute controller */
#define OVERSCAN	0x11
#define SHOW		0x20		/* as index: the screen is on again */
#define VIDEO_ON	8		/* in the mode control register */
#define DACS		(256 * 3)	/* bytes of the colours: red, green and blue */
#define MODE_NOT_CLEARED 0x80		/* in the BIOS's egaInfo: the last mode was set with NO_CLEAR */
#define EGA_NOT_ACTIVE	8		/* and there, too */

#if defined(TDW) || defined(TD286)
extern unsigned planeSegment;		/* SCRNINIT.C: the selector of the adapter's graphics memory */
#endif

/* the 6845's registers 0 to 15 for the graphics of a Hercules. Only the first 12 are written */
char herculesTiming[16] = {
	0x35, 0x2D, 0x2E, 0x07, 0x5B, 0x02, 0x57, 0x57,
	0x02, 0x03, 0, 0, 0, 0, 0, 0
};

/* the video BIOS, which may change SI, DI and BP. The other registers are the caller's */
void far int10(void)
{
#ifdef TD286
	asm	push	ds
	realInt10();
	asm	pop	ds
#else
#ifdef TDW
	/* Windows does the older functions itself; those above 10h, but not 13h and 1Ah, go to the BIOS in real mode */
	if (_AH > 0x10 && _AH != 0x13 && _AH != 0x1A) {
		asm	push	ds
		realInt10();
		asm	pop	ds
	} else
#endif
	{
		asm	push	bp
		asm	push	si
		asm	push	di
		asm	int	VIDEO
		asm	pop	di
		asm	pop	si
		asm	pop	bp
	}
#endif
}

/* the screen of an MDA or CGA goes dark, and comes back. Both keep the registers */
void far pascal screenOff(videoState *v)
{
	asm	push	ax
	asm	push	bx
	asm	push	dx
	asm	push	es
	if (v->adapter & (VA_MDA | VA_CGA)) {
		_DX = v->port + 4;
		_AL = v->modeRegister & ~VIDEO_ON;
		asm	out	dx, al
		asm	jmp	short $+2
		asm	les	bx, DGROUP:biosModeControl
		asm	mov	es:[bx], al
	}
	asm	pop	es
	asm	pop	dx
	asm	pop	bx
	asm	pop	ax
}

void far pascal screenOn(videoState *v)
{
	asm	push	ax
	asm	push	bx
	asm	push	dx
	asm	push	es
	if (v->adapter & (VA_MDA | VA_CGA)) {
		_DX = v->port + 4;
		_AL = v->modeRegister | VIDEO_ON;
		asm	out	dx, al
		asm	jmp	short $+2
		asm	les	bx, DGROUP:biosModeControl
		asm	mov	es:[bx], al
	}
	asm	pop	es
	asm	pop	dx
	asm	pop	bx
	asm	pop	ax
}

/* sets the register AL, whose index port is DX, to AH */
static void near setRegister(void)
{
	asm	out	dx, al
	asm	jmp	short $+2
	asm	xchg	ah, al
	asm	inc	dx
	asm	out	dx, al
	asm	jmp	short $+2
	asm	xchg	ah, al
	asm	dec	dx
}

/* 4096 bytes from offset SI of the adapter's memory to es:di */
static void near readPlane(void)
{
	asm	xor	bx, bx
	if (egaPlanes & PS_ODD_EVEN)
		asm	inc	bx
	asm	push	ds
#if defined(TDW) || defined(TD286)
	asm	mov	ds, DGROUP:planeSegment
#else
	asm	mov	ax, 0A000h
	asm	mov	ds, ax
#endif
	asm	mov	cx, 4096
	asm	cld
next:
	asm	movsb
	asm	or	bx, bx
	asm	jz	single
	asm	lodsb
single:
	asm	loop	next
	asm	pop	ds
}

/* the characters' shapes from plane 2 to savedPlane, and back */
void far savePlane(void)
{
	_DX = GRAPHICS_INDEX;
	_AX = 0x0204;				/* read plane 2 */
	setRegister();
	if ((egaPlanes & PS_ODD_EVEN) == 0) {
		_AX = 0x0005;			/* no odd and even addresses */
		setRegister();
	}
	egaPlanes |= PS_FONT_SAVED;
	asm	les	di, DGROUP:savedPlane
	asm	xor	si, si
	readPlane();
	if (egaPlanes & PS_ODD_EVEN)
		_SI = 0x4000;
	readPlane();
}

/* 4096 bytes from es:si to offset DI of the adapter's memory */
static void near writePlane(void)
{
	asm	push	ds
	asm	push	es
	asm	xor	bx, bx
	if (egaPlanes & PS_ODD_EVEN)
		asm	inc	bx
	asm	push	es
#if defined(TDW) || defined(TD286)
	asm	mov	es, DGROUP:planeSegment
#else
	asm	mov	ax, 0A000h
	asm	mov	es, ax
#endif
	asm	mov	cx, 4096
	asm	pop	ds
	asm	cld
next:
	asm	movsb
	asm	or	bx, bx
	asm	jz	single
	asm	stosb
single:
	asm	loop	next
	asm	pop	es
	asm	pop	ds
}

void far restorePlane(void)
{
	_DX = SEQUENCER_INDEX;
	_AX = 0x0402;				/* write plane 2 */
	setRegister();
	asm	xor	di, di
	asm	les	si, DGROUP:savedPlane
	writePlane();
	if (egaPlanes & PS_ODD_EVEN)
		_DI = 0x4000;
	writePlane();
	_AX = 0x0F02;				/* write all planes */
	setRegister();
}

static void near pascal setBiosMode(unsigned char mode)
{
	_AX = mode;
	int10();
	*biosEgaInfo &= ~MODE_NOT_CLEARED;
}

void far pascal setVideo7Mode(unsigned char mode)
{
	_BL = mode;
	_AX = VIDEO7_SET_MODE;
	int10();
	*biosEgaInfo &= ~MODE_NOT_CLEARED;
}

/* changes from the mode of one screen to that of another. On an MDA or CGA the 6845 is set here, because the BIOS
   would clear the memory */
void far pascal setMode(videoState *from, videoState *to)
{
	_CL = to->realMode;
	to->realMode &= ~NO_CLEAR;
	if (to->adapter & VA_VIDEO7) {
		setVideo7Mode(_CX);
		return;
	}
	if (to->adapter & VA_NEWER || to->computer & PC_JUNIOR) {
		setBiosMode(_CX);
		return;
	}
	if (to->otherAdapter & VA_NEWER)
		*biosEgaInfo |= EGA_NOT_ACTIVE;
#ifdef TDW
	if (_CL & M_ANOTHER || from->realMode & M_ANOTHER || !(_CL & NO_CLEAR) | !(to->adapter & VA_HERCULES)) {
#else
	if (_CL & M_ANOTHER || from->realMode & M_ANOTHER || !(_CL & NO_CLEAR)) {
#endif
		_AH = VB_SET_MODE;
		_AL = _CL;
		int10();
	} else {
		_DX = to->port;
		_AL = to->realMode;
		_CX = to->adapter;
		if (_CX & VA_HERCULES && _AL == MODE_HERCULES) {
			_BX = (unsigned)herculesTiming;
			_ES = _AX = _DS;
		} else {
#ifdef TDW
			char far *table, far *reached;

			asm	push	ax
			asm	push	cx
			asm	push	dx
			table = *(char far * far *)REACH(timings);
			reached = REACH(table);			/* 40 columns */
			_ES = FP_SEG(reached);
			_BX = FP_OFF(reached);
			asm	pop	dx
			asm	pop	cx
			asm	pop	ax
#else
			asm	les	bx, DGROUP:timings
			asm	les	bx, es:[bx]		/* 40 columns */
#endif
			if (_AL >= GREY_MODE) {
				_BX += 16;			/* 80 columns */
				if (_AL >= 4) {
					_BX += 16;		/* graphics */
					if (_AL == MONO_MODE)
						_BX += 16;	/* MDA */
				}
			}
		}
		_CX = _CX & VA_HERCULES ? 12 : 16;
		disable();
		screenOff(from);
		_AL = 0;
next:
		_AH = *(char _es *)_BX;
		_BX++;
		setRegister();
		_AL++;
		asm	loop	next
		screenOn(to);
		enable();
	}
}

/* the 256 colours of a VGA, its 16 palette registers from the last to the first, and the colour of the border */
void far pascal readColours(char far *to)
{
	int i;
	char far *p = to;

	outportb(DAC_READ, 0);
	for (i = 0; i < DACS; i++)
		*p++ = inportb(DAC_DATA);
	asm	push	di
	asm	mov	cx, 16
	asm	les	di, to
	asm	add	di, DACS
	asm	cld
next:
	asm	mov	dx, STATUS
	asm	in	al, dx
	asm	mov	dl, ATTRIBUTE
	asm	mov	al, cl
	asm	dec	al
	asm	out	dx, al
	asm	jmp	short $+2
	asm	inc	dx
	asm	in	al, dx
	asm	jmp	short $+2
	asm	stosb
	asm	loop	next
	asm	mov	dl, STATUS and 0FFh
	asm	in	al, dx
	asm	mov	dl, ATTRIBUTE
	asm	mov	al, OVERSCAN
	asm	out	dx, al
	asm	jmp	short $+2
	asm	inc	dx
	asm	in	al, dx
	asm	jmp	short $+2
	asm	stosb
	asm	mov	dl, STATUS and 0FFh
	asm	in	al, dx
	asm	mov	dl, ATTRIBUTE
	asm	mov	al, SHOW
	asm	out	dx, al
	asm	jmp	short $+2
	asm	pop	di
}

/* sets what readColours() has read */
void far pascal writeColours(char far *from)
{
	int i;
	char far *p = from;

	outportb(DAC_WRITE, 0);
	for (i = 0; i < DACS; i++)
		outportb(DAC_DATA, *p++);
	asm	mov	cx, 16
	asm	les	bx, from
	asm	add	bx, DACS
	asm	mov	dx, STATUS
	asm	in	al, dx
	asm	mov	dl, ATTRIBUTE
next:
	asm	mov	al, cl
	asm	dec	al
	asm	out	dx, al
	asm	jmp	short $+2
	asm	mov	al, es:[bx]
	asm	inc	bx
	asm	out	dx, al
	asm	jmp	short $+2
	asm	loop	next
	asm	mov	al, OVERSCAN
	asm	out	dx, al
	asm	jmp	short $+2
	asm	mov	al, es:[bx]
	asm	out	dx, al
	asm	jmp	short $+2
	asm	mov	al, SHOW
	asm	out	dx, al
	asm	jmp	short $+2
}
