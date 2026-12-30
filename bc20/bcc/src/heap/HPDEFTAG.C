/* target: CODE_2_R3504 */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: returns the default owner tag for new heap nodes. Entry points:
   GET_DEFAULT_OWNER_TAG. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: returns HEAP_DEFAULT_OWNER_TAG, the owner tag (see HPOWNTAG.C)
   that new heap blocks are given at the moment. */
#include "DATA.H"
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
unsigned char HEAP_ENTRY GET_DEFAULT_OWNER_TAG(void)   /* Returns the owner tag new heap blocks are given. */
{
    return HEAP_DEFAULT_OWNER_TAG;
}
