/* opts: -O -Z */
/* HEAPLEN.C: _heaplen, the size of the near heap */
#include <dos.h>

unsigned _heaplen = 0;          /* 0: whatever is left of the data segment */
