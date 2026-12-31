/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The 8087's exception flags. */
#include <float.h>
#include <_math.h>

/* _status87: the exception flags, the emulator's too */
unsigned _status87(void)
{
    unsigned status;

    asm fstsw   status
    asm fwait
    asm mov     ax, status
#if !defined(BC30) || !defined(_Windows)      /* the emulator for Windows keeps none of its own */
    asm or      al, byte ptr ss:_emu[EMU_STATUS]
#endif
    asm and     ax, 3Dh                 /* all but the denormal flag */
    return _AX;
}
