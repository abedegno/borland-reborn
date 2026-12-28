/* opts: -B -Tm2 -O -Z */
/* MEMCHR.C: memchr() finds the first byte equal to c in the n bytes at s; NULL if there is none */
#include <mem.h>
#include <_asm.h>
void *memchr(const void *s, int c, size_t n)
{
#if !LDATA
    _ES = _DS;
#endif
    asm LES_ di, s
    asm mov cx, n
    asm jcxz missing
    asm mov al, byte ptr c
    asm cld
    asm repne scasb
    asm je found
missing:
#if LDATA
    asm xor di, di
    asm mov es, di
#endif
    asm mov di, 1       /* so that the decrement below gives offset 0 */
found:
    asm dec di
#if LDATA
    return (void _es *)_DI;
#else
    return (void *)_DI;
#endif
}
