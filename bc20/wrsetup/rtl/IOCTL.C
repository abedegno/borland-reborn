/* opts: -W -B -O -Z */
/* IOCTL.C: ioctl() for Windows, DOS call 44h, control of a device, as it was before Borland C++ 2.0. It is
   CS.LIB's source (../../rtl/lib/clib/IOCTL.C) without the far data of the other models. The released
   module for Windows loads dx first. */
#define __IN_IOCTL		/* io.h: declare ioctl without its arguments */
#include <io.h>

int pascal near __IOerror(int dosError);

int ioctl(handle, func, argdx, argcx)
int handle;
int func;
void *argdx;
int argcx;
{
	asm	mov	ah, 44h
	asm	mov	al, byte ptr func
	asm	mov	bx, handle
	asm	mov	cx, argcx
	asm	mov	dx, argdx
	asm	int	21h
	asm	jc	failed
	if (func == 0)
		return _DX;
	return _AX;
failed:
	return __IOerror(_AX);
}
