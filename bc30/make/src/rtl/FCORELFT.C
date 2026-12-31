/* opts: -O */
/* FCORELFT.C: farcoreleft(), how much memory the DOS extender has left */
#include <dos.h>
#include <alloc.h>

#define EXTENDER	0xFB42		/* AX for a function of the DOS extender on interrupt 2Fh */
#define FREE_MEMORY	3

unsigned long farcoreleft(void)
{
    unsigned long left = 0;

    _AX = EXTENDER;
    _BX = FREE_MEMORY;
    geninterrupt(0x2F);
    ((unsigned *)&left)[0] = _AX;	/* in paragraphs */
    ((unsigned *)&left)[1] = _DX;
    left = left << 4;
    return left;
}
