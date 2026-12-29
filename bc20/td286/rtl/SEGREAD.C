/* opts: -mm */
/* SEGREAD.C: segread() stores the segment registers */
#include <dos.h>
void segread(struct SREGS *segtbl)
{
    asm mov si, segtbl
    asm mov [si], es
    asm mov [si + 2], cs
    asm mov [si + 4], ss
    asm mov [si + 6], ds
}
