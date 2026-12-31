/* opts: -O1 */
/* FBRK.C: _brk() and _sbrk(), the end of the far heap */
#include <stdio.h>
#include <dos.h>
#include <_heap.h>
#define KBYTES(paragraphs) ((paragraphs) >> 6)

static unsigned lastsize = 0;       /* the program's size in K when DOS last gave memory */

/* makes the program's DOS block reach addr, in steps of 1K, and moves the end of the
   heap there. Gives 0 if DOS has not enough, and then _heaptop is what there is. */
static int pascal near growto(void huge *addr)
{
    unsigned size, most;

    size = FP_SEG(addr) + 1;
    size -= _psp;
    size = KBYTES(size + 63);
    if (size == lastsize) {
        _brklvl = addr;
        return 1;
    }
    size <<= 6;
    most = FP_SEG(_heaptop);
    if (size + _psp > most) size = most - _psp;
    most = setblock(_psp, size);
    if (most == -1) {               /* -1: it worked; else the largest size there is */
        lastsize = KBYTES(size);
        _brklvl = addr;
        return 1;
    }
    _heaptop = MK_FP(_psp + most, 0);
    return 0;
}

/* sets the end of the far heap; gives -1 if it cannot */
int near _brk(void huge *addr)
{
    if (addr < _heapbase || addr > _heaptop || !growto(addr)) return -1;
    return 0;
}

/* moves the end of the far heap by so many bytes; gives where it was, or -1 */
void far * near _sbrk(long increment)
{
    char huge *addr;
    void far *old;

    if (((long)FP_SEG(_brklvl) << 4) + FP_OFF(_brklvl) + increment > 0xFFFFFL) return (void far *)-1L;
    addr = (char huge *)_brklvl + increment;
    if (addr < _heapbase || addr > _heaptop) return (void far *)-1L;
    old = _brklvl;
    if (!growto(addr)) return (void far *)-1L;
    return old;
}
