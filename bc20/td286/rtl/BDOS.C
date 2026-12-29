/* opts: -mm */
/* BDOS.C: bdos() makes the DOS call dosfun with dosdx in DX and dosal in AL */
#include <dos.h>
int bdos(int dosfun, unsigned dosdx, unsigned dosal)
{
    _SI; _DI;                   /* match: saves the two, which the library's compiler did for geninterrupt() alone */
    _AH = dosfun;
    _AL = dosal;
    _DX = dosdx;
    geninterrupt(0x21);
    return _AX;
}
