/* opts: -B -Tm2 -O -Z */
/* MEMCCPY.C: memccpy() copies at most n bytes from src to dest, up to and with the first byte equal
   to c. Returns the address after that one in dest, or NULL if it was not found. */
#include <mem.h>
#include <_asm.h>
void *memccpy(void *dest, const void *src, int c, size_t n)
{
#if !LDATA
    _ES = _DS;
#endif
    asm LES_ di, src
    asm mov cx, n
    asm jcxz missing
    asm mov bx, cx
    asm mov al, byte ptr c
    asm cld
    asm repne scasb
    PUSH_DS
    asm sub bx, cx
    asm mov cx, bx
    asm LES_ di, dest
    asm LDS_ si, src
    asm shr cx, 1
    asm rep movsw
    asm jnc even
    asm movsb
even:
    POP_DS
#if LDATA
    asm mov dx, es
#endif
    asm cmp al, ES_ [di - 1]
    asm mov ax, di
    asm je found
missing:
    asm xor ax, ax
#if LDATA
    asm cwd
#endif
found:
    return;                     /* the result is in AX or DX:AX */
}
