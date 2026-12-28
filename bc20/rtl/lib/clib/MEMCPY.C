/* opts: -B -Tm2 -O -Z */
/* MEMCPY.C: memcpy() copies n bytes from src to dest, a word at a time; returns dest */
#include <mem.h>
#include <_asm.h>
#undef memcpy
void *memcpy(void *dest, const void *src, size_t n)
{
#if !LDATA
    _ES = _DS;
#endif
#if SAVES_DS
    asm mov dx, ds              /* a huge model function saves DS itself */
#endif
    asm LES_ di, dest
    asm LDS_ si, src
    asm mov cx, n
    asm shr cx, 1
    asm cld
    asm rep movsw
    asm jnc even
    asm movsb
even:
#if SAVES_DS
    asm mov ds, dx
#endif
    return dest;
}
