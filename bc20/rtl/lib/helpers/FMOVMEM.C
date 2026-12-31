/* opts: -B -Tm2 -O -Z -ml */
/* FMOVMEM.C: _fmovmem() and _fmemmove() copy memory that may overlap: from the last byte down if
   the source is below the destination. */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <_asm.h>

#ifdef BC30
#define CONST const
#else
#define CONST
#endif

void far _fmovmem(CONST void far *src, void far *dest, unsigned length)
{
    FAR_SAVE_DS
    if ((void huge *)src < (void huge *)dest) {
        asm std;
        _AX = 1;
    } else {
        asm cld;
        _AX = 0;
    }
    asm lds     si, src;
    asm les     di, dest;
    asm mov     cx, length;
    asm or      ax, ax;
    asm jz      upward;
    asm add     si, cx;
    asm dec     si;
    asm add     di, cx;
    asm dec     di;
upward:
    asm test    di, 1;
    asm jz      aligned;
    asm jcxz    done;
    asm movsb;
    asm dec     cx;
aligned:
    asm sub     si, ax;                 /* going down, a word is addressed by its low byte */
    asm sub     di, ax;
    asm shr     cx, 1;
    asm rep     movsw;
    asm jnc     done;
    asm add     si, ax;
    asm add     di, ax;
    asm movsb;
done:
    asm cld;
    FAR_RESTORE_DS
}

void far * far _fmemmove(void far *dest, const void far *src, size_t n)
{
    _fmovmem((void far *)src, dest, n);
    return dest;
}
