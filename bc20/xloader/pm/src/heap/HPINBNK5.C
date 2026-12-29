/* target: PM_HPINBNK5 */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Protected mode: the same C as BCC.EXE's, built with -1 (186 code) against
   the protected-mode node and bank-record layout in RHHEAP.H. */
/* Role: far-memory heap: HANDLE_IS_DISCARDED tells whether a handle's node currently lives in
   bank 5. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: far entry: nonzero when the block behind a handle word is in
   bank 5, that is, discarded or not yet loaded (only its descriptor
   exists). */
/* Complete reconstruction, original0094:2C7B..2CA7/full44. */
#include <dos.h>
#include "RHHEAP.H"
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,
    unsigned int far *node_offset);

static unsigned int far pascal _loadds HANDLE_IS_DISCARDED(unsigned int far *handle)
{
    HeapNode near *node;
    return RESOLVE_HANDLE(*handle,(unsigned int far *)&node)==5;
}

/* Protected mode only (no real-mode counterpart).  A near relay that sits between
   HANDLE_IS_DISCARDED and INIT_HEAP.  BCCX.OVY's call in it goes to its own entry (the
   displacement is -6, back to the routine's start), so the build compiled it as a
   call to itself.  Nothing in the program is found to reach it; kept as the image
   has it. */
static void near pascal RELAY_IS_DISCARDED(void)
{
    RELAY_IS_DISCARDED();
}
