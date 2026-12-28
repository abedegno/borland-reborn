/* opts: -B -Tm2 -O -Z */
/* VRAM.C: __vptr() and __vram() */
#include <dos.h>
#include <_video.h>

/* the address of column x, row y of the screen, counted from 1 */
void far * pascal near __vptr(int x, int y)
{
	/* bug: the 2 multiplies _video.displayofs too, which is right only while it is 0 */
	return MK_FP(_video.displayseg, (_video.displayofs + (y - 1) * _video.screenwidth + (x - 1)) * 2);
}

/* copies len characters with their attributes from src to dst, with no snow when one is a CGA's screen */
void pascal near __vram(void far *dst, void far *src, int len)
{
	int snow = _video.snow;

	asm	push	ds
	asm	mov	cx, len
	asm	jcxz	done
	asm	les	di, dst
	asm	lds	si, src
	asm	cld
	asm	cmp	si, di
	asm	jnb	start
	asm	mov	ax, cx			/* from the end, for dst may overlap */
	asm	dec	ax
	asm	shl	ax, 1
	asm	add	si, ax
	asm	add	di, ax
	asm	std
start:
	asm	cmp	word ptr snow, 0
	asm	jne	cga
	asm	rep	movsw
	asm	jmp	short done
cga:
	asm	mov	dx, 3DAh		/* the CGA's status: bit 0 is set in the retrace */
	asm	mov	ax, es
	asm	mov	bx, ds
	asm	cmp	ax, bx
	asm	je	inside
to:						/* between memory and the screen */
	asm	cli
to1:
	asm	in	al, dx
	asm	ror	al, 1
	asm	jc	to1
to2:
	asm	in	al, dx
	asm	ror	al, 1
	asm	jnc	to2
	asm	movsw
	asm	sti
	asm	loop	to
	asm	jmp	short done
inside:						/* from the screen to the screen */
	asm	cli
from1:
	asm	in	al, dx
	asm	ror	al, 1
	asm	jc	from1
from2:
	asm	in	al, dx
	asm	ror	al, 1
	asm	jnc	from2
	asm	lodsw
	asm	sti
	asm	mov	bx, ax
to3:
	asm	in	al, dx
	asm	ror	al, 1
	asm	jc	to3
to4:
	asm	in	al, dx
	asm	ror	al, 1
	asm	jnc	to4
	asm	mov	ax, bx
	asm	stosw
	asm	sti
	asm	loop	inside
done:
	asm	cld
	asm	pop	ds
}
