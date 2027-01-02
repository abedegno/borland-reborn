/* target: seg042 */
/* opts: -mm -p -Y -Z -d -y */
/* in 3.0: 38 at 0146 */
/* opts101: -mm -p -Y -O -Z -d -y -TjNOSMART */
/* ADAPTER.C: what the IDE does with the registers of the video adapters itself, without the BIOS: the font in plane 2 of an EGA or VGA,
   the mode of an MDA, a CGA or a Hercules, and the palette of a VGA. The debugger has the same file in a later form
   (td/src/screen/ADAPTER.C) */
#pragma inline
#include <dos.h>
#include "HANDLES.H"
#include "VIDEO.H"

#define GRAPHICS_INDEX	0x3CE
#define SEQUENCER_INDEX	0x3C4
#define VIDEO_MEMORY	0xA000
#define FONT_PLANE	4096		/* bytes that are moved at once */
#define STATUS		0x3DA		/* reading it makes the attribute controller expect an index */
#define ATTRIBUTE	0xC0		/* the low byte of 3C0h: the attribute controller */
#define OVERSCAN	0x11
#define SHOW		0x20		/* as index: the screen is on again */
#define VIDEO_ON	8		/* in the mode control register */
#define MODE_NOT_CLEARED 0x80		/* in the BIOS's egaInfo: the last mode was set with NO_CLEAR */
#define EGA_NOT_ACTIVE	8		/* and there, too */
#define COMPAQ_VIDEO	0x40		/* realMode: a mode that is set over other ports */

/* the 6845's registers 0 to 11 for the graphics of a Hercules */
char herculesTiming[12] = {
	0x35, 0x2D, 0x2E, 0x07, 0x5B, 0x02, 0x57, 0x57,
	0x02, 0x03, 0, 0
};

#ifdef TC101
#define NEAR_20
#else
#define NEAR_20 near		/* only in 2.0 */
#endif

/* the screen of an MDA or CGA goes dark, and comes back. Both keep the registers */
void far screenOff(videoState *v)
{
	asm	push	ax
	asm	push	bx
	asm	push	dx
	asm	push	es
	if (v->adapter & (VA_MDA | VA_CGA)) {
		_DX = v->port + 4;
		if (v->realMode & COMPAQ_VIDEO) {
			_AL = 0x14;
			asm	out	dx, al
			asm	jmp	short $+2
			_AL = 1;
			_DL = 0xDE;
			asm	out	dx, al
			asm	jmp	short $+2
			_AL = 0x14;
		} else {
			_AL = v->modeRegister & ~VIDEO_ON;
			asm	out	dx, al
			asm	jmp	short $+2
		}
		asm	les	bx, DGROUP:biosModeControl
		asm	mov	es:[bx], al
	}
	asm	pop	es
	asm	pop	dx
	asm	pop	bx
	asm	pop	ax
}

void far screenOn(videoState *v)
{
	asm	push	ax
	asm	push	bx
	asm	push	dx
	asm	push	es
	if (v->adapter & (VA_MDA | VA_CGA)) {
		_DX = v->port + 4;
		if (v->realMode & COMPAQ_VIDEO) {
			_AL = 1;
			_DL = 0xDE;
			asm	out	dx, al
			asm	jmp	short $+2
			_DL = 0xD8;
		}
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
static void NEAR_20 setRegister(void)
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

/* bytes from offset SI of the adapter's memory to es:di */
static void NEAR_20 readPlane(void)
{
#ifdef TC101
	asm	xor	bx, bx
	if (egaPlanes & PS_ODD_EVEN)
		asm	inc	bx
	asm	push	ds
	asm	mov	ax, VIDEO_MEMORY
	asm	mov	ds, ax
#else
	asm	push	ds
	asm	push	es
	selectorOf(VIDEO_MEMORY, 0xFFFF);
	asm	mov	dx, ax
	asm	xor	bx, bx
	if (egaPlanes & PS_ODD_EVEN)
		asm	inc	bx
	asm	mov	ds, dx
#endif
	asm	mov	cx, FONT_PLANE
	asm	cld
next:
	asm	movsb
	asm	or	bx, bx
	asm	jz	single
	asm	lodsb
single:
	asm	loop	next
#ifdef TC101
	asm	pop	ds
#else
	asm	pop	es
	asm	pop	ds
	asm	push	es
	freeSelector(_DX);
	asm	pop	es
#endif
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
	handleAddress(savedPlane);
	asm	mov	es, dx
	asm	xchg	di, ax
	asm	xor	si, si
	readPlane();
	if (egaPlanes & PS_ODD_EVEN)
		_SI = 0x4000;
	readPlane();
}

/* bytes from es:si to offset DI of the adapter's memory */
static void NEAR_20 writePlane(void)
{
	asm	push	ds
	asm	push	es
#ifndef TC101
	selectorOf(VIDEO_MEMORY, 0xFFFF);
	asm	mov	dx, ax
#endif
	asm	xor	bx, bx
	if (egaPlanes & PS_ODD_EVEN)
		asm	inc	bx
	asm	push	es
#ifdef TC101
	asm	mov	ax, VIDEO_MEMORY
	asm	mov	es, ax
#else
	asm	mov	es, dx
#endif
	asm	mov	cx, FONT_PLANE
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
#ifndef TC101
	asm	push	es
	freeSelector(_DX);
	asm	pop	es
#endif
}

void far restorePlane(void)
{
	handleAddress(savedPlane);
	asm	mov	es, dx
	asm	xchg	si, ax
	_DX = SEQUENCER_INDEX;
	_AX = 0x0402;				/* write plane 2 */
	setRegister();
	asm	xor	di, di
	writePlane();
	if (egaPlanes & PS_ODD_EVEN)
		_DI = 0x4000;
	writePlane();
#ifndef TC101
	_DX = SEQUENCER_INDEX;
#endif
	_AX = 0x0F02;				/* write all planes */
	setRegister();
}

static void NEAR_20 setBiosMode(unsigned char mode)
{
	_AX = mode;
	VIDEO_CALL();
	*biosEgaInfo &= ~MODE_NOT_CLEARED;
}

static void NEAR_20 setVideo7Mode(unsigned char mode)
{
	_BL = mode;
	_AX = VIDEO7_SET_MODE;
	VIDEO_CALL();
	*biosEgaInfo &= ~MODE_NOT_CLEARED;
}

/* changes from the mode of one screen to that of another. On an MDA or CGA the 6845 is set here, because the BIOS would clear the
   memory */
void far setMode(videoState *from, videoState *to)
{
	_CX = to->realMode;
	to->realMode &= ~NO_CLEAR;
	_AX = to->adapter;
	if (_AX & VA_VIDEO7) {
		setVideo7Mode(_CX);
#if defined(TC101) || defined(BC30)
		return;
	} else if (_AX & VA_NEWER || to->computer & PC_JUNIOR) {
		setBiosMode(_CX);
		return;
	}
#else
done:
		return;
	}
	if (_AX & VA_NEWER || to->computer & PC_JUNIOR) {
		setBiosMode(_CX);
		goto done;			/* match: without this the compiler makes a longer jump */
	}
#endif
	if (to->otherAdapter & VA_NEWER)
		*biosEgaInfo |= EGA_NOT_ACTIVE;
	_DX = to->port;
	_AX = _CX & MODE_BITS;
	if (!(_CX & NO_CLEAR))
		VIDEO_CALL();
	else {
		_CX = to->adapter;
		if (_CX & VA_HERCULES && _AX == MODE_HERCULES) {
			_BX = (unsigned)herculesTiming;
			_ES = _DS;
		} else {
			asm	les	bx, DGROUP:timings
#ifndef BC30
			asm	les	bx, es:[bx]		/* 40 columns */
#endif
			if (_AX >= GREY_MODE) {
				_BX += 16;			/* 80 columns */
				if (_AX >= 4) {
					_BX += 16;		/* graphics */
					if (_AX == MONO_MODE)
						_BX += 16;	/* MDA */
				}
			}
		}
		_CX = _CX & VA_HERCULES ? 12 : 16;
		disable();
		screenOff(from);
		_AL = 0;
next:
		asm	mov	ah, es:[bx]
		asm	inc	bx
		setRegister();
		asm	inc	al
		asm	loop	next
		screenOn(to);
		enable();
	}
}

/* the 16 palette registers of a VGA, from the last to the first, and the colour of the border */
void far readPalette(char far *to)
{
	asm	mov	cx, 16
	asm	les	di, to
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
}

/* sets what readPalette() has read */
void far writePalette(char far *from)
{
	asm	mov	cx, 16
	asm	les	bx, from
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
