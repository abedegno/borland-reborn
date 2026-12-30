/* target: CODE_2_RT2F09 */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: far wrapper that resolves a heap handle word to its bank and node.
   Entry points: RESOLVE_HANDLE_FAR. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: far wrapper of RESOLVE_HANDLE (HPDISP.C) for code outside
   CODE_2: resolves a heap handle word to its bank (returned) and node offset
   (stored through offset). */
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,unsigned int far *offset);
unsigned int HEAP_ENTRY RESOLVE_HANDLE_FAR(unsigned int handle,unsigned int far *offset)   /* Returns the bank of a heap handle word and stores its node offset. */
{
    return RESOLVE_HANDLE(handle,offset);
}
