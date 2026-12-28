/* opts: -B -O -Z */
/* FWRITE: write an array to a stream */
#include <stdio.h>
#include <_clib1.h>

/* gives the number of whole elements written. With far data an array of 64K or more is
   written element by element; with near data there can be none. */
size_t fwrite(const void *ptr, register size_t size, size_t n, FILE *fp)
{
    unsigned long total;
#if defined(__COMPACT__) || defined(__LARGE__) || defined(__HUGE__)
    register unsigned i;

    if (size == 0) return n;
    if ((total = (unsigned long)size * n) < 0x10000L)
        return (unsigned)__fputn(ptr, (unsigned)total, fp) / size;
    for (i = 0; i < n; i++) {
        if ((total = (unsigned)__fputn(ptr, size, fp)) != size) return i;
        ptr = (char huge *)ptr + size;
    }
    return n;
#else

    if (size == 0) return n;
    if ((total = (unsigned long)size * n) < 0x10000L)
        return (unsigned)__fputn(ptr, (unsigned)total, fp) / size;
    return 0;
#endif
}
