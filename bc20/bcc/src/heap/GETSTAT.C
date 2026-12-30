/* target: CODE_2_GETSTAT */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: returns HEAP_STATUS, the result of the last heap call. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: far entry that returns HEAP_STATUS, the result of the last heap
   call: 0, or 1000h (no memory), 1001h (no descriptors), 1002h (bad handle
   or argument), 1003h (swap-file error). */
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
extern unsigned int HEAP_STATUS;
static unsigned int HEAP_ENTRY GET_HEAP_STATUS(void)   /* Returns HEAP_STATUS, the result of the last heap call. */
{
    return HEAP_STATUS;
}
