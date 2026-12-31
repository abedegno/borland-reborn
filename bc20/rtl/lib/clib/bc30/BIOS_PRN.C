/* opts: -B -Tm2 -O1 */
/* BIOS_PRN.C: _bios_printer(), BIOS call for the printer (interrupt 17h); returns the status byte */
#include <bios.h>

unsigned _bios_printer(unsigned cmd, unsigned port, unsigned data)
{
    asm mov ah, byte ptr cmd
    asm mov al, byte ptr data
    asm mov dx, port
    asm int 17h
    return _AH;
}
