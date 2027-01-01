/* segment: 6 at 1451 */
/* in BCC: 30 at 14CD */
/* in the IDE: 157 at 15A2 */
/* opts: -B */
/* FINDTYPE.C: the search for a pointer type.  A program has many of them, so it is in assembler. */
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"
#include "TYPEPOOL.H"

/* the pointer type that is like the wanted one, or 0 */
TYPE far pascal FIND_POINTER_TYPE(struct Type far *wanted, int size)
{
    struct TypeBlock far *block;
    unsigned type;
    int count;

    for (block = POINTER_TYPES.first; block; block = block->next) {
        type = (unsigned) (block + 1);
        count = block->used;
        asm {
            push    ds
            mov     ax, size
            mov     dx, count
            les     di, wanted
            mov     si, type
            mov     ds, word ptr block+2
        }
    compare:
        asm {
            mov     cx, es:[di+5]               /* target */
            cmp     cx, [si+5]
            je      maybe
        }
    other:
        asm {
            add     si, ax
            dec     dx
            jnz     compare
            pop     ds
        }
    }
    return 0;

maybe:
    asm {
        mov     cx, es:[di+7]
        cmp     cx, [si+7]
        jne     other
        mov     cl, es:[di]                     /* kind */
        cmp     cl, [si]
        jne     other
        mov     cl, es:[di+4]                   /* attributes */
        cmp     cl, [si+4]
        jne     other
        mov     cl, es:[di+0Dh]                 /* mode */
        cmp     cl, [si+0Dh]
        jne     other
        mov     cx, es:[di+9]                   /* base */
        cmp     cx, [si+9]
        jne     other
        mov     cx, es:[di+0Bh]
        cmp     cx, [si+0Bh]
        jne     other
        mov     ax, si
        mov     dx, ds
        pop     ds
    }
    /* the result is in DX:AX */
}
