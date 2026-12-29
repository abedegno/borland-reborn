/* opts: -mm */
/* MEMCMP.C: memcmp() compares n bytes; below, equal to or above 0 as s1 is less, equal or more */
#include <mem.h>
int memcmp(const void *s1, const void *s2, size_t n)
{
    asm mov cx, n
    asm jcxz same
    asm mov si, s1
    asm mov di, s2
    asm mov ax, ds
    asm mov es, ax
    asm cld
    asm repe cmpsb
    asm mov al, [si - 1]
    asm xor ah, ah
    asm mov cl, [di - 1]
    asm xor ch, ch
    asm sub ax, cx
done:
    return _AX;
same:
    asm xor ax, ax
    goto done;
}
