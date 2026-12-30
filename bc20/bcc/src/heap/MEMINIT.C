/* target: CODE_5_C5INIT */
/* opts: -mm -G- -O -Z -p */
/* Role: far-memory heap: start-up memory initialisation; sets up the main heap with the
   out-of-memory handler, probably adopts the start-up code region as heap space. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: INIT_MEMORY_MANAGER runs once at start-up and brings up BCC's
   far heap (see src/heap/HEAPMAIN.C's overview).  The heap gets the
   paragraphs from HEAP_START_SEG up to HEAP_START_SEG + HEAP_SIZE_PARAS, or up
   to EXTENDER_HEAP_TOP when DOS_HOST_MODE is 8 (probably running under a DOS
   extender); handle-item pages of FEh bytes (rounded down to FCh);
   OUT_OF_MEMORY_HANDLER as the status hook; and no swap file.  If that
   fails BCC reports "Out of memory" and exits.  Then the regions from
   INIT_REGION_START_MARK to
   INIT_END_C_START_MARK are adopted into the heap, the default owner tag is
   set to 42h (SET_DEFAULT_OWNER_TAG stores HEAP_DEFAULT_OWNER_TAG), and the malloc pool
   (MALLOC_POOL_SEG, a POOLS.C pool) gets an empty block that is fixed at the
   low end of the heap. */
#include "VERSION.H"
#ifdef TC101       /* 1.01's mark has a second name for its use as the end of this region */
#define INIT_END_C_START_MARK INIT_REGION_END_MARK
#endif
#include <dos.h>
#include "DATA.H"
#include "HEAP.H"
#include "MSG.H"
typedef void (far cdecl *ErrorCallback)();
extern int far pascal INIT_HEAP(unsigned int,unsigned int,unsigned int,ErrorCallback,char far *);
extern void far cdecl OUT_OF_MEMORY_HANDLER();
/* Address-only references to original far export stubs. */
extern void far pascal INIT_REGION_START_MARK(void),INIT_END_C_START_MARK(void);
extern void far cdecl REPORT_ERROR(int,...);
extern void far pascal EXIT(int);
extern unsigned int far pascal POOL_INIT(unsigned int far *,unsigned int);
extern unsigned int far pascal FIX_HEAP_NODE_LOW(unsigned int far *);
STATIC_20 void far pascal INIT_MEMORY_MANAGER(void)   /* Brings up the far heap at start-up and sets up the malloc pool; exits on out of memory. */
{
#ifndef TC101
    register unsigned int limit;
    if(DOS_HOST_MODE==8) limit=EXTENDER_HEAP_TOP;
    else limit=HEAP_START_SEG+HEAP_SIZE_PARAS;
#endif
#ifdef TC101
    if(INIT_HEAP(HEAP_START_SEG,HEAP_START_SEG+HEAP_SIZE_PARAS,0xFE,OUT_OF_MEMORY_HANDLER,(char far *)0)) {
#else
    if(INIT_HEAP(HEAP_START_SEG,limit,0xFE,OUT_OF_MEMORY_HANDLER,(char far *)0)) {
#endif
        REPORT_ERROR(MSG_OUT_MEMORY);
        EXIT(1);
    }
    ADOPT_EXTERNAL_REGIONS(FP_SEG(INIT_REGION_START_MARK),FP_SEG(INIT_END_C_START_MARK));
    SET_DEFAULT_OWNER_TAG(0x42);
    POOL_INIT(&MALLOC_POOL_SEG,0);
    FIX_HEAP_NODE_LOW(&MALLOC_POOL_SEG);
}
#ifdef TC101       /* 1.01 has these in one file: its relocations run from the last one back to the first */
#include "BANKINIT.C"
#include "EXECMEM.C"
#include "POOLMARK.C"
#include "R5ALLOC.C"
#include "OOMHAND.C"
#endif
