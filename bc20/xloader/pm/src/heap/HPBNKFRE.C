/* target: PM_HPBNKFRE */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Protected mode only: BCC.EXE has no counterpart (its bank code never asked for
   a bank's free space in bytes, see HPSPACE.C for the nearest relative). */
/* Role: far-memory heap: RH_BANK_FREE_SPACE returns the free space of the current bank,
   counting what could still be reclaimed.  Entry points: RH_BANK_FREE_SPACE. */
/* Overview: called with DS = a bank's heap segment.  A slack figure is built from the
   bank's own words (overlay_size added) and, for bank 0, from the extender's second heap
   segment (DS:06E0 of the program's data) with the reserve overlay_reserve taken off.  If the
   result is negative flag 40h is set on the bank (and the free size is reduced by
   the shortfall unless flag 1 is set); otherwise flag 40h is cleared.  Returns the
   bank's free_size (plus the shortfall in the first case).  Static copy of the
   program's DS lives in HEAP_PROGRAM_DS (in the code segment). */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int HEAP_SEGMENT_6DE;   /* program DS:06DE */
extern unsigned int HEAP_SEGMENT_6E0;   /* program DS:06E0 */

unsigned long near pascal RH_BANK_FREE_SPACE(void)
{
    long space;
    asm push ds;
    if(ACTIVE_HEAP.bank_number==0) {
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        if(HEAP_SEGMENT_6E0!=0) {
            _DS=HEAP_SEGMENT_6E0;
            space=ACTIVE_HEAP.free_size+ACTIVE_HEAP.overlay_size-ACTIVE_HEAP.overlay_reserve;
        }
        else
            space=0;
    }
    else {
        asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
        _DS=HEAP_SEGMENT_6DE;
        space=ACTIVE_HEAP.free_size+ACTIVE_HEAP.overlay_size-ACTIVE_HEAP.overlay_reserve;
    }
    asm pop ds;
    space+=ACTIVE_HEAP.overlay_size;
    if(space<0) {
        ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags|0x40;
        if(ACTIVE_HEAP.bank_flags&1)
            return ACTIVE_HEAP.free_size;
        return ACTIVE_HEAP.free_size+space;
    }
    ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags&0xbf;
    return ACTIVE_HEAP.free_size;
}
