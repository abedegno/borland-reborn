/* opts: -O */
/* DOSGDRIV.C: _dos_getdrive() and _dos_setdrive() */
#include <dos.h>

void _dos_getdrive(unsigned *drive)
{
    _AH = 0x19;
    geninterrupt(0x21);
    _AH = 0;
    *drive = _AX + 1;
}

void _dos_setdrive(unsigned drive, unsigned *drives)
{
    _AL = drive;
    _AL--;
    _DL = _AL;
    _AH = 0x0E;
    geninterrupt(0x21);
    _AH = 0;
    *drives = _AX;
}
