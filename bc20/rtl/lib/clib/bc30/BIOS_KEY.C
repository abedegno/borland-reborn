/* opts: -B -Tm2 -O1 */
/* BIOS_KEY.C: _bios_keybrd(), keyboard BIOS call (interrupt 16h). cmd 0 waits for a key, 1 looks whether
   one is there (0 if not), 2 returns the shift state. */
#include <bios.h>
unsigned _bios_keybrd(unsigned cmd)
{
    asm xor al, al
    asm mov ah, byte ptr cmd
    asm int 16h
    asm jz noKey
    asm test byte ptr cmd, 1
    asm jnz done                /* bug: this and not the other test should be for function 1: no key gives 0FFFFh */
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
