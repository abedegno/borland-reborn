/* opts: -O1 */
/* DOSKEEP.C: _dos_keep() */
#include <dos.h>
#include <process.h>

/* leaves the program and keeps size paragraphs of it in memory */
void _dos_keep(unsigned char status, unsigned size)
{
    _cexit();
    _DX = size;
    _AL = status;
    _AH = 0x31;
    geninterrupt(0x21);
}
