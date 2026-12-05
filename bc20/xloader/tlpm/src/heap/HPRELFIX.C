/* target: TL_HPRELFIX */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: RH_RELEASE_DESCRIPTOR frees a node's block: free list, then merge. */
/* Overview: every bank's default release hook (hook_24), called directly
   from HEAP_FREE_ITEM and RH_TRY_FLAG40.  This is TLINK's RH_RELEASE_DESCRIPTOR
   (TLINK's HPRELND.C) cut down for TLINKX: the protected-mode heap has no
   fixed-low/fixed-high regions, so there is no RH_RELEASE_SPECIAL call
   (TLINK's HPRELFIX.C function is gone) and no movable-area test with
   RH_MARK_FREE_AND_MERGE; the block always joins the free list and is merged
   with its free neighbours.  BCCX.OVY has no separate function for this.
   Returns 0.  The file keeps the HPRELFIX name of the slot it occupies. */
#include "RHHEAP.H"
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
extern void near pascal RH_COALESCE_FREE(HeapNode near *node);
unsigned int near pascal RH_RELEASE_DESCRIPTOR(HeapNode near *node)
{
    ADD_FREE_NODE(node);
    RH_COALESCE_FREE(node);
    return 0;
}
