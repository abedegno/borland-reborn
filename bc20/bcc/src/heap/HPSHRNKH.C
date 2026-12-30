/* target: CODE_2_R1A1A */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: SHRINK_HEAP_FULLY shrinks the heap as far as it will go and
   returns the new top. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: far entry: SHRINK_HEAP_TO(FFFFh), shrink bank 0 as far as it
   goes; returns the new top paragraph. */
#ifdef TC101
#define HEAP_ENTRY huge pascal          /* Turbo C 2.0 has no _loadds; its huge functions load DS too */
#else
#define HEAP_ENTRY far pascal _loadds
#endif
extern unsigned int far pascal SHRINK_HEAP_TO(unsigned int);
static unsigned int HEAP_ENTRY SHRINK_HEAP_FULLY(void)   /* Shrinks bank 0 as far as it goes; returns the new top paragraph. */
{
    return SHRINK_HEAP_TO(0xffffU);
}
