/* SUBALLOC.H: what the heap of small blocks, ASMMEM.ASM, keeps for each program that uses the run-time library as a DLL */
#ifndef __SUBALLOC_H
#define __SUBALLOC_H

struct TSubAllocClientData {
    void far *MemBlockPtr;              /* the first of its global blocks */
    int MemBlockCount;                  /* how many there are */
};

#ifdef __cplusplus
extern "C"
#endif
struct TSubAllocClientData far *far _Cdecl GetSubAllocClientData(void);          /* RTLDATA.CPP */

#endif
