/* target: CODE_2_RH2C7B */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -r- */
/* Role: far-memory heap: HANDLE_IS_DISCARDED tells whether a handle's node currently lives in
   bank 5. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: far entry: nonzero when the block behind a handle word is in
   bank 5, that is, discarded or not yet loaded (only its descriptor
   exists). */
#include <dos.h>
#include "RHHEAP.H"
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,
    unsigned int far *node_offset);
/* Returns nonzero when the block behind a handle word is in bank 5 (discarded). */
unsigned int HEAP_ENTRY HANDLE_IS_DISCARDED(unsigned int far *handle)
{
    HeapNode near *node;
    return RESOLVE_HANDLE(*handle,(unsigned int far *)&node)==5;
}
