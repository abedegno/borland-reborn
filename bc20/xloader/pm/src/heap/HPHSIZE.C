/* target: PM_HPHSIZE */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: HANDLE_BLOCK_SIZE returns the size of the block behind a handle.
   Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: far entry that returns the byte size last asked for (request_size) of
   the block behind a handle word, in whatever bank it is. */
/* Protected mode (PM_HPHSIZE): the same C; request_size is at +0Ch in the protected-mode node
   and the 186 `leave' ends the frame (-1). */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
extern unsigned int near pascal BCC_POOL_RESOLVE_WORD(unsigned int handle,
    unsigned int far *node_offset);

static unsigned int far pascal _loadds HANDLE_BLOCK_SIZE(unsigned int far *handle)
{
    HeapNode near *node;
    unsigned int bank;
    bank=BCC_POOL_RESOLVE_WORD(*handle,(unsigned int far *)&node);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    return node->request_size;
}
