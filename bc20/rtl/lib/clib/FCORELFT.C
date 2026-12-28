/* opts: -O -Z */
/* FCORELFT: how much far heap is left */
#include <stdio.h>
#include <alloc.h>
#include <_clib1.h>

/* gives the bytes between the end of the far heap and the end of the program's memory,
   less one paragraph for a block's header */
unsigned long farcoreleft(void)
{
    unsigned long left = 0;

    left = (char huge *)_heaptop - (char huge *)_brklvl;
    if (left > 16) left -= 16;
    left &= 0xFFFFFFF0L;
    return left;
}
