/* opts: -B -Tm2 -O -Z */
/* COUNTRY.C: country() gets country-dependent data into *cp, or with cp of offset -1 sets the
   country. Returns cp, or NULL if DOS refuses. */
#include <stddef.h>
#include <dos.h>
#include <_asm.h>
#if __TURBOC__ < 0x295
#define COUNTRY country			/* as Turbo C 2.01's DOS.H has it */
#endif
struct COUNTRY *country(int xcode, struct COUNTRY *cp)
{
    PUSH_DS
    asm LDS_ dx, cp
    asm mov ah, 38h
    asm mov al, byte ptr xcode
    asm int 21h
    POP_DS
    asm jc failed
    return cp;
failed:
    return NULL;
}
