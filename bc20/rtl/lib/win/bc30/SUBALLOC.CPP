/* opts: -O1 */
/* library: CWIN */
/* SUBALLOC.CPP: where the heap of ASMMEM.ASM keeps its state for this program. A DLL that serves several programs can
   have its own GetSubAllocClientData, with a heap for each. */
#ifndef _RTLDLL                         /* the DLL has it: this module is empty in its library */
struct heapState {
    void far *blocks;                   /* the first of its global blocks */
    unsigned count;                     /* how many there are */
};

extern "C" struct heapState far *far GetSubAllocClientData(void);

struct heapState SubAllocClientData;

struct heapState far *far GetSubAllocClientData(void)
{
    return &SubAllocClientData;
}
#endif
