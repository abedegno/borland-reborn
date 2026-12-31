/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The 8087's exception flags, read and cleared. */
#include <float.h>
#include <_math.h>

/* _clear87: clears the exception flags; returns them as they were, the emulator's too */
unsigned _clear87(void)
{
    unsigned status;

    asm fstsw   status
    asm sub     ax, ax
#if !defined(BC30) || !defined(_Windows)      /* the emulator for Windows keeps none of its own */
    asm xchg    al, byte ptr ss:_emu[EMU_STATUS]
#endif
    asm fclex
    asm or      ax, status
    asm and     ax, 3Dh                 /* all but the denormal flag */
    return _AX;
}
