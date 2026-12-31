/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The 8087's control word. */
#include <float.h>
#include <_math.h>

/* _control87: changes the bits of the control word that mask selects to those of value; returns the
   new control word */
unsigned _control87(unsigned value, unsigned mask)
{
    unsigned control;

    asm fstcw   control
    asm mov     ax, value
    asm mov     bx, mask
    asm and     ax, bx
    asm not     bx
    asm fwait
    asm mov     dx, control
    asm and     dx, bx
#if defined(BC30) && defined(_Windows)
    asm or      ax, dx
#else
    asm or      dx, ax
    asm mov     cl, dl
    asm and     cl, 3Fh                 /* the emulator keeps the exception masks */
    asm mov     byte ptr ss:_emu[EMU_CONTROL], cl
    asm mov     ax, dx
    asm cmp     byte ptr ss:_emu[EMU_8087], 0
    asm je      load
    asm mov     ax, dx
    asm and     ax, 0FFFDh              /* a real coprocessor before the 80387 must report denormals */
    asm cmp     byte ptr ss:_emu[EMU_8087], 3
    asm jl      load
    asm or      al, 2
load:
#endif
    asm mov     control, ax
    asm fldcw   control
#if !defined(BC30) || !defined(_Windows)
    asm xchg    ax, dx
#endif
    return _AX;
}
