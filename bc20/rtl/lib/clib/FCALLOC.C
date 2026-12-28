/* opts: -B -Tm2 -O -Z */
/* FCALLOC.C: farcalloc() allocates nunits * unitsz bytes from the far heap and clears them */
#include <alloc.h>
#include <mem.h>
#include <_asm.h>
#define CHUNK 64000U            /* bytes cleared at a time */
#if LDATA
#define fill(p, n, c) setmem(p, n, c)
#else
/* setmem for a far block */
static void pascal near fill(void far *dest, unsigned length, char value)
{
    asm les di, dest
    asm mov cx, length
    asm mov al, value
    asm rep stosb
}
#endif
/* bug: the product is not checked, so a size of 4 GB or more gives a block that is too small. */
void far *farcalloc(unsigned long nunits, unsigned long unitsz)
{
    char far *block;
    char huge *p;
    register unsigned n;
    nunits *= unitsz;
    if ((block = farmalloc(nunits)) != NULL) {
        p = block;
        while (nunits) {
            n = nunits > CHUNK ? CHUNK : (unsigned)nunits;
            fill((void far *)p, n, 0);
            p += n;
            nunits -= n;
        }
    }
    return block;
}
