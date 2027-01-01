/* opts: -B -Tm2 -O -Z */
/* GETENV.C: getenv(), the value of an environment variable, or NULL */
#include <stdlib.h>
#include <_asm.h>
#include <_rtldll.h>
/* AH holds the name's first letter, CX its length and DI the string in hand. */
char *_FARFUNC getenv(const char *name)
{
    char **entry;
#if LDATA
    asm les di, name
    asm mov ax, es
    asm or ax, di
#else
    asm mov di, name
    asm push ds
    asm pop es
    asm or di, di
#endif
    asm jz missing
    asm mov al, 0
    asm mov ah, ES_ [di]
    asm mov cx, 0FFFFh
    asm cld
    asm repne scasb
    asm not cx
    asm dec cx
    asm jz missing
#if LDATA
#ifdef __HUGE__
    asm mov di, seg environ
    asm mov ds, di
#endif
    asm les di, environ
    asm mov word ptr entry + 2, es
    asm mov bx, es
    asm or bx, di
    asm mov word ptr entry, di
#else
    asm mov di, environ
    asm or di, di
    asm mov entry, di
#endif
    asm jnz look
missing:
    return NULL;
next:
#if LDATA
    asm add word ptr entry, 4
    asm les di, entry
look:
    asm les di, es:[di]
    asm mov bx, es
    asm or bx, di
#else
    asm add entry, 2
    asm mov di, entry
look:
    asm mov di, [di]
    asm or di, di
#endif
    asm jz missing
    asm mov al, ES_ [di]
    asm or al, al
    asm jz missing
    asm cmp ah, al
    asm jne next
    asm mov bx, cx
    asm cmp byte ptr ES_ [bx + di], '='
    asm jne next
    PUSH_DS
    asm LDS_ si, name
    asm repe cmpsb
    POP_DS
    asm xchg cx, bx
    asm jne next
    asm inc di                  /* past the '=' */
#if LDATA
    return (char _es *)_DI;
#else
    return (char *)_DI;
#endif
}
