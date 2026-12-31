/* opts: -B -Tm2 -O1 */
/* BIOS_COM.C: _bios_serialcom(), BIOS call for the serial ports (interrupt 14h) */
#include <bios.h>

unsigned _bios_serialcom(unsigned cmd, unsigned port, unsigned data)
{
    asm mov ah, byte ptr cmd
    asm mov al, byte ptr data
    asm mov dx, port
    asm int 14h
    return _AX;
}
