/* target: CODE_2_RH0D8E */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -r- */
/* Role: far-memory heap: RH_AVAILABLE_SPACE returns the free space in the active heap,
   probably less a reserve kept for overlay code nodes. Entry points: RH_AVAILABLE_SPACE.
   Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: RH_AVAILABLE_SPACE returns the free space of the active bank in
   units, as the allocators and RECLAIM_FOR_SPACE judge it.  overlay_size is the
   total size of nodes flagged 400h (probably overlay code) and overlay_reserve the
   reserve kept for them (SET_MEMORY_LIMIT).  While they use less than the
   reserve, the shortfall is held back from other allocations and bank_flags &
   40h is set; an allocation for a NODE_OVERLAY node (bank_flags & 1, set by
   ALLOC_BANK0_NODE) may use it all. */
#include "RHHEAP.H"
unsigned int near pascal RH_AVAILABLE_SPACE(void)   /* Returns the active bank's free space in units, less any reserve held back for 400h nodes. */
{
    int difference=ACTIVE_HEAP.overlay_size-ACTIVE_HEAP.overlay_reserve;
    if(difference<0) {
#ifdef TC101
        ACTIVE_HEAP.bank_flags|=0x40;
#else
        ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags|0x40;
#endif
        if((unsigned char)(ACTIVE_HEAP.bank_flags&1))
            return ACTIVE_HEAP.free_size;
        else
            return ACTIVE_HEAP.free_size+difference;
    } else
#ifdef TC101
        ACTIVE_HEAP.bank_flags&=~0x40;
#else
        ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags&~0x40;
#endif
    return ACTIVE_HEAP.free_size;
}
