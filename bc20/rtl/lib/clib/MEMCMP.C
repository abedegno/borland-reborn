/* opts: -B -Tm2 -O -Z */
/* MEMCMP.C: memcmp() compares n bytes; below, equal to or above 0 as s1 is less, equal or more */
#include <mem.h>
#include <_asm.h>
int memcmp(const void *s1, const void *s2, size_t n)
{
    PUSH_DS
    asm mov ax, n
    asm mov cx, ax
    asm jcxz done
    asm LDS_ si, s1
    asm LES_ di, s2
#if !LDATA
    _ES = _DS;
#endif
    asm cld
    asm repe cmpsb
    asm mov al, [si - 1]
    asm xor ah, ah
    asm mov cl, ES_ [di - 1]
    asm xor ch, ch
done:
    POP_DS
    asm sub ax, cx
    return _AX;
}
