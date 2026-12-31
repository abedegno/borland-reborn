/* opts: -B -Tm2 -O -Z */
/* BIOSDISK.C: biosdisk(), disk BIOS call (interrupt 13h); returns the status byte */
#include <bios.h>
#include <_asm.h>
int biosdisk(int cmd, int drive, int head, int track, int sector, int nsects, void *buffer)
{
#if !LDATA
    asm push ds
    asm pop es
#endif
    asm mov ah, byte ptr cmd
    asm mov al, byte ptr nsects
    asm LES_ bx, buffer
    asm mov cx, track           /* the track's two high bits go in the top of CL */
    asm shr cx, 1
    asm shr cx, 1
    asm and cl, 0C0h
    asm add cl, byte ptr sector
    asm mov ch, byte ptr track
    asm mov dh, byte ptr head
    asm mov dl, byte ptr drive
    asm int 13h
    asm cmp byte ptr cmd, 8     /* get drive parameters: they come back in CX and DX */
    asm jne done
#ifdef BC30
    asm LES_ bx, buffer         /* the BIOS may have changed them */
#endif
    asm mov ES_ [bx], cx
    asm mov ES_ [bx + 2], dx
done:
    return _AH;
}
