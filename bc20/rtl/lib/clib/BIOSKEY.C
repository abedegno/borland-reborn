/* opts: -B -Tm2 -O -Z */
/* BIOSKEY.C: bioskey(), keyboard BIOS call (interrupt 16h). cmd 0 waits for a key, 1 looks whether
   one is there (0 if not), 2 returns the shift state. */
#include <bios.h>
int bioskey(int cmd)
{
#ifndef TC101
    asm xor al, al
#endif
    asm mov ah, byte ptr cmd
    asm int 16h
    asm jz noKey
    asm test byte ptr cmd, 1
#ifdef BC30
    asm jz done                 /* 2.0 has it the wrong way round */
#else
    asm jnz done
#endif
    asm or ax, ax
    asm jnz done
    asm mov ax, 0FFFFh          /* Ctrl-Break leaves a key of 0; give -1 for it */
    asm jmp short done
noKey:                          /* ZF means this only after function 1 */
    asm test byte ptr cmd, 1
    asm jz done
    asm xor ax, ax
done:
    return _AX;
}
