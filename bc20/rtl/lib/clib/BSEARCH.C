/* opts: -O -Z */
/* BSEARCH.C: bsearch(), binary search in a sorted array */
#include <stdlib.h>
#include <_rtldll.h>

/* finds the element that equals *key; base[0..n-1] is what is left to search */
void *_FARFUNC bsearch(const void *key, const void *base, size_t n, size_t width,
              int cdecl (*fcmp)(const void *, const void *))
{
    char *low, *probe;
    size_t half;
    int order;

    for (low = (char *)base; n > 0; ) {
        half = n >> 1;
        probe = low + half * width;
        order = (*fcmp)(key, probe);
        if (order == 0) return probe;
        if (order < 0) n = half;
        else {
            low = probe + width;
            n = n - half - 1;
        }
    }
    return NULL;
}
