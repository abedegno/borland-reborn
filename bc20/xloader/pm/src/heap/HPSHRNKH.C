/* target: PM_HPSHRNKH */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: SHRINK_HEAP_FULLY shrinks the heap as far as it will go. */
/* Overview: far entry: SHRINK_HEAP_TO(FFFFh), as in HPSHRNKH.C of BCC.EXE. */
extern unsigned int far pascal SHRINK_HEAP_TO(unsigned int limit);

static unsigned int far pascal _loadds SHRINK_HEAP_FULLY(void)
{
    return SHRINK_HEAP_TO(0xFFFFU);
}
