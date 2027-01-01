/* opts: -O1 */
/* library: CWIN */
/* FHEAP.CPP: the far heap, with the flags for GlobalAlloc as an argument. ASMMEM.ASM does the work: it cuts small blocks
   out of larger global ones, and gives a big block, at offset 0, a global one of its own. */
#include <windows.h>
#include <dos.h>
#include <string.h>
#include <_winrtl.h>
#include <_rtldll.h>

#define CLEARABLE 65535UL               /* _fmemset takes less than this */

extern "C" {

/* These have their arguments and results in registers. */
void far RLSMEM(void);                  /* frees ES:DI */
void far GETMEM(void);                  /* ES:DI = a block of DX:AX bytes */
void far SIZMEM(void);                  /* DX:AX = the size of ES:DI */

void far *_FARFUNC _farmallocf(unsigned long size, unsigned flags);
void far *_FARFUNC _farcallocf(unsigned long count, unsigned long size, unsigned flags);
void _FARFUNC _farfreef(void far *block, unsigned flags);
void far *_FARFUNC _farreallocf(void far *block, unsigned long size, unsigned flags);

}

void far *_FARFUNC _farmallocf(unsigned long size, unsigned flags)
{
    unsigned saved;
    void far *block;

    if (size == 0)
        return NULL;
    saved = _WinAllocFlag;
    _WinAllocFlag = flags;
    asm mov     dx, word ptr size+2
    asm mov     ax, word ptr size
    asm push    si
    asm call    far ptr GETMEM
    asm pop     si
    asm mov     word ptr block+2, es
    asm mov     word ptr block, di
    _WinAllocFlag = saved;
    return block;
}

/* bug: when there is no memory, _fmemset gets a NULL pointer */
void far *_FARFUNC _farcallocf(unsigned long count, unsigned long size, unsigned flags)
{
    unsigned long total;
    unsigned saved;
    void far *block;

    total = size * count;
    saved = _WinAllocFlag;
    _WinAllocFlag = flags | GMEM_ZEROINIT;
    asm mov     dx, word ptr total+2
    asm mov     ax, word ptr total
    asm push    si
    asm call    far ptr GETMEM
    asm pop     si
    asm mov     word ptr block+2, es
    asm mov     word ptr block, di
    if (total < CLEARABLE)              /* a small block may have been in use before */
        _fmemset(block, 0, (unsigned) total);
    _WinAllocFlag = saved;
    return block;
}

void _FARFUNC _farfreef(void far *block, unsigned flags)
{
    unsigned saved;

    if (block != NULL) {
        saved = _WinAllocFlag;
        _WinAllocFlag = flags;
        asm les     di, block
        asm push    si
        asm call    far ptr RLSMEM
        asm pop     si
        _WinAllocFlag = saved;
    }
}

void far *_FARFUNC _farreallocf(void far *block, unsigned long size, unsigned flags)
{
    if (block == NULL)
        return _farmallocf(size, flags);
    if (size == 0) {
        _farfreef(block, flags);
        return NULL;
    }
    if (FP_OFF(block) == 0) {           /* a global block of its own */
        HANDLE handle = 0;              /* match: BC30RTL.DLL's debugging information shows a value that is not used */

        if ((handle = (HANDLE) GlobalHandle(FP_SEG(block))) != 0) {
            GlobalUnlock(handle);
            /* bug: when this fails, the old block stays, but unlocked */
            if ((handle = GlobalReAlloc(handle, size, GMEM_MOVEABLE | _WinAllocFlag)) != 0)
                return GlobalLock(handle);
        }
    } else {
        void far *bigger;
        unsigned long oldSize;

        bigger = _farmallocf(size, flags);
        if (bigger != NULL) {
            asm les     di, block
            asm push    si
            asm call    far ptr SIZMEM
            asm pop     si
            asm mov     word ptr oldSize+2, dx
            asm mov     word ptr oldSize, ax
            _fmemcpy(bigger, block, (unsigned) (size > oldSize ? oldSize : size));
            _farfreef(block, flags);
            return bigger;
        }
    }
    return NULL;
}
