/* opts: -B -Tm2 -O -Z */
/* MOVMEM.C: movmem() and memmove() copy a block that may overlap its destination */
#include <mem.h>
#include <_asm.h>
/* Copies up from the start, or down from the end if dest lies above src. AX is 0 or 1 to
   match: the string instructions work on the byte or word at SI and DI, so going down they
   start 1 below. Downwards every word copied is at an odd address, which costs time. */
#ifdef BC30
void movmem(const void *src, void *dest, unsigned length)
#else
void movmem(void *src, void *dest, unsigned length)
#endif
{
#if LDATA
    SAVE_DS
    if ((void huge *)src < (void huge *)dest) {
#else
    _ES = _DS;
    if (src < dest) {
#endif
        asm std
        _AX = 1;
    } else {
        asm cld
        _AX = 0;
    }
    asm LDS_ si, src
    asm LES_ di, dest
    asm mov cx, length
    asm or ax, ax
    asm jz forward
    asm add si, cx
    asm dec si
    asm add di, cx
    asm dec di
forward:
    asm test di, 1
    asm jz words
    asm jcxz done
    asm movsb
    asm dec cx
words:
    asm sub si, ax
    asm sub di, ax
    asm shr cx, 1
    asm rep movsw
    asm jnc done
    asm add si, ax
    asm add di, ax
    asm movsb
done:
    asm cld
#if LDATA
    RESTORE_DS
#endif
}
/* copies n bytes from src to dest; returns dest */
void *memmove(void *dest, const void *src, size_t n)
{
    movmem((void *)src, dest, n);
    return dest;
}
