/* target: CODE_2_RH2C48 */
/* opts: -mm -G -O -Z -p -r- */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -r- -B */
/* Role: far-memory heap: HANDLE_BLOCK_SIZE returns the size of the block behind a handle.
   Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: far entry that returns the byte size last asked for (request_size) of
   the block behind a handle word, in whatever bank it is. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,
    unsigned int far *node_offset);
/* Returns the requested byte size (request_size) of the block behind a handle word. */
static unsigned int HEAP_ENTRY HANDLE_BLOCK_SIZE(unsigned int far *handle)
{
    HeapNode near *node;
    unsigned int bank;
    bank=RESOLVE_HANDLE(*handle,(unsigned int far *)&node);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    return node->request_size;
}
