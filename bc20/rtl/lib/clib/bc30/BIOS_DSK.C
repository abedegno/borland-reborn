/* opts: -B -Tm2 -O1 */
/* BIOS_DSK.C: _bios_disk(), disk BIOS call (interrupt 13h) */
#include <bios.h>
#include <_asm.h>

unsigned _bios_disk(unsigned cmd, struct diskinfo_t *info)
{
#if !LDATA
    asm push ds
    asm pop es
#endif
    asm LES_ bx, info
    asm mov ah, byte ptr cmd
    asm mov al, byte ptr ES_ [bx].nsectors
    asm mov cx, ES_ [bx].track      /* the track's two high bits go in the top of CL */
    asm shr cx, 1
    asm shr cx, 1
    asm and cl, 0C0h
    asm add cl, byte ptr ES_ [bx].sector
    asm mov ch, byte ptr ES_ [bx].track
    asm mov dh, byte ptr ES_ [bx].head
    asm mov dl, byte ptr ES_ [bx].drive
    asm les bx, ES_ [bx].buffer
    asm int 13h
    return _AX;
}
