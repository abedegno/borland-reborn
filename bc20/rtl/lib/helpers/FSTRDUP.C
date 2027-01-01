/* opts: -O -Z -ml */
/* FSTRDUP.C: _fstrdup(), a copy of a string in the far heap; 0 if there is no room */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <_heap.h>
#ifdef _RTLDLL
#include <alloc.h>
#define _ffarmalloc farmalloc           /* one model only in the DLL */
#endif

char far * far _fstrdup(const char far *s)
{
    char far *copy;
    register size_t size;
    size = _fstrlen(s) + 1;
    if ((copy = _ffarmalloc(size)) != 0) _fmemcpy(copy, s, size);
    return copy;
}
