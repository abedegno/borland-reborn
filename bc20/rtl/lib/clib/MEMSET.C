/* opts: -B -Tm2 -O -Z */
/* MEMSET.C: setmem() and memset() fill a block of memory with one byte value */
#include <mem.h>
#include <_asm.h>
#undef setmem
#undef memset
/* fills length bytes at dest with value: an odd first byte alone, then whole words */
void setmem(void *dest, unsigned length, char value)
{
#if !LDATA
    _ES = _DS;
#endif
    asm LES_ di, dest
    asm mov cx, length
    asm mov al, value
    asm mov ah, al
    asm cld
    asm test di, 1
    asm jz aligned
    asm jcxz done
    asm stosb
    asm dec cx
aligned:
    asm shr cx, 1
    asm rep stosw
    asm jnc done
    asm stosb
done:
    ;
}
/* fills n bytes at s with c; returns s */
void *memset(void *s, int c, size_t n)
{
    setmem(s, n, c);
    return s;
}
