/* opts: -B -Tm2 -O -Z */
/* COUNTRY.C: country() gets country-dependent data into *cp, or with cp of offset -1 sets the
   country. Returns cp, or NULL if DOS refuses. */
#include <stddef.h>
#include <dos.h>
#include <_asm.h>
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
