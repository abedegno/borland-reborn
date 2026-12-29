/* target: MEMINIT */
/* opts: -mm -G- -O -Z -p -zCCODE5 */
/* link: -zCCODE5 gives this file the code segment it shares with the other files of frame 0485h (one segment, one frame in CPP.EXE; the name itself is not in the EXE). */
/* The same file as bcc's src/heap/MEMINIT.C, with "CPP.EXE:" at the differences, and the bank
   set-up of BANKINIT.C after it , reduced to the EMS bank. */
/* Role: far-memory heap: start-up memory initialisation; sets up the main heap with the
   out-of-memory handler, and the malloc pool. */
/* Overview: INIT_MEMORY_MANAGER runs once at start-up (CPPMAIN.C calls it)
   and brings up CPP's far heap (see src/heap/HEAPMAIN.C's overview).  The
   heap gets the paragraphs from HEAP_START_SEG up to HEAP_START_SEG +
   HEAP_SIZE_PARAS; handle-item pages of FEh bytes (rounded down to FCh);
   OUT_OF_MEMORY_HANDLER as the status hook; and no swap file.  If that
   fails CPP reports "Out of memory" and exits.  Then the default owner tag
   is set to 42h (SET_DEFAULT_OWNER_TAG stores HEAP_DEFAULT_OWNER_TAG), and
   the malloc pool (MALLOC_POOL_SEG, a POOLS.C pool) gets an empty block that
   is fixed at the low end of the heap.  (BCC.EXE's version also handles a
   DOS extender and adopts its start-up regions into the heap;
   INIT_REGION_START_MARK and INIT_END_C_START_MARK below are declared but
   not used here.) */
/* One file in CPP.EXE: one set of switches (-G- and -B) gives the bytes of all six functions, and
   their relocations run through the whole range in one sequence (up in 2.0, down in 1.01, which
   did not go through TASM). BCC.EXE has the last three parts in files of their own (bcc's
   POOLMARK.C, R5ALLOC.C, OOMHAND.C). */
#ifndef TC101   /* 1.01 compiles this file directly, 2.0 through TASM (as -B does) */
#pragma inline
#endif
#include <dos.h>
#include "DATA.H"
#include "HEAP.H"
#include "MSG.H"
#include "OVL.H"
typedef void (far cdecl *ErrorCallback)();
extern int far pascal INIT_HEAP(unsigned int,unsigned int,unsigned int,ErrorCallback,char far *);
extern void far cdecl OUT_OF_MEMORY_HANDLER();
/* Address-only references to original far export stubs. */
extern void far pascal INIT_REGION_START_MARK(void),INIT_END_C_START_MARK(void);
extern void far cdecl REPORT_ERROR(int,...);
extern void far cdecl exit(int);
extern unsigned int far pascal POOL_INIT(unsigned int far *,unsigned int);
extern unsigned int far pascal FIX_HEAP_NODE_LOW(unsigned int far *);
/* link: INIT_MEMORY_MANAGER is not static here: other files call it (CPP.EXE has no overlay stubs to reach a static). */
void far pascal INIT_MEMORY_MANAGER(void)
{
    /* CPP.EXE: no DOS-extender case and no adopted start-up regions
      ; limit is on the stack (dec sp; dec sp at 4853), not
       a register variable; CPP's start-up has a cdecl exit. */
#ifdef TC101
    if(INIT_HEAP(HEAP_START_SEG,HEAP_START_SEG+HEAP_SIZE_PARAS,0xFE,OUT_OF_MEMORY_HANDLER,(char far *)0)) {
#else
    unsigned int limit;
    limit=HEAP_START_SEG+HEAP_SIZE_PARAS;
    if(INIT_HEAP(HEAP_START_SEG,limit,0xFE,OUT_OF_MEMORY_HANDLER,(char far *)0)) {
#endif
        REPORT_ERROR(MSG_OUT_MEMORY);
        exit(1);
    }
    SET_DEFAULT_OWNER_TAG(0x42);
    POOL_INIT(&MALLOC_POOL_SEG,0);
    FIX_HEAP_NODE_LOW(&MALLOC_POOL_SEG);
}

/* ---- from heap/BANKINIT.C ---- */
extern long far pascal _loadds INIT_EMS_BANK(unsigned int handle,unsigned int first,
    unsigned int pages);
/* Set up the EMS bank when EMS_PAGE_LIMIT allows it (not negative).  It is
   static and nothing in this file calls it, so it is never called in
   CPP.EXE.
   CPP.EXE: no extended-memory bank set-up after it. */
static void far pascal INIT_EMS_EXT_BANKS(void)
{
    if(EMS_PAGE_LIMIT>=0) INIT_EMS_BANK(0,0,EMS_PAGE_LIMIT);
}

/* ---- mark and release of the malloc pool ---- */
/* Role: far-memory heap: saves and restores the length mark of the malloc pool (mark and
   release).  Called from OPTIONS.C and INITPOOL.C. */
/* Overview: mark and release for the malloc pool.  The malloc pool is a
   POOLS.C pool of four words: MALLOC_POOL_SEG (segment, the heap handle
   word), the capacity, MALLOC_POOL_LENGTH (bytes used) and MALLOC_POOL_WORD6
   (its free-list head).  SAVE_MALLOC_POOL_MARK remembers the used length
   in MALLOC_POOL_LENGTH_MARK; RESTORE_MALLOC_POOL_MARK sets it back and
   empties the free list, which drops everything allocated since the mark. */
/* link: SAVE_MALLOC_POOL_MARK is not static here: other files call it (CPP.EXE has no overlay stubs to reach a static). */
unsigned int far pascal SAVE_MALLOC_POOL_MARK(void)
{
    return MALLOC_POOL_LENGTH_MARK=MALLOC_POOL_LENGTH;
}
/* link: RESTORE_MALLOC_POOL_MARK is not static here: other files call it (CPP.EXE has no overlay stubs to reach a static). */
unsigned int far pascal RESTORE_MALLOC_POOL_MARK(void)
{
    MALLOC_POOL_WORD6=0;
    return MALLOC_POOL_LENGTH=MALLOC_POOL_LENGTH_MARK;
}

/* ---- malloc ---- */
/* Role: run-time library: MALLOC allocates a word-rounded block from the malloc pool and
   returns a far pointer to it. Entry points: MALLOC. */
/* Overview: the program's malloc.  MALLOC rounds the size up to an even number of
   bytes, takes the block from the pool whose segment is MALLOC_POOL_SEG
   (POOL_ALLOC in heap/POOLS.C returns the offset inside that segment) and
   builds the far pointer from the two.  Callers in CPP.EXE are the driver and
   option code (CONFIG, OPTIONS, DRVLINK); BCC.EXE's precompiled-header code,
   another caller there, is not in CPP.EXE.  There is no matching free here. */
void far * far pascal MALLOC(register unsigned int size)   /* Allocates size bytes, rounded up to even, from the malloc pool. */
{
    ++size;
    size&=~1;
    return MK_FP(MALLOC_POOL_SEG,POOL_ALLOC(&MALLOC_POOL_SEG,size));
}

/* ---- the out-of-memory handler ---- */
/* Role: far-memory heap: out-of-memory callback; frees the name and hash pools, then
   reports "Out of memory" and exits or reports it as fatal. */
/* Overview: the heap's status hook (HEAP_HOOK_CALLSITE, installed by
   INIT_MEMORY_MANAGER through INIT_HEAP).  In CPP.EXE the heap calls it,
   with no arguments, when an allocation finds no room or a handle is bad
   (HEAP_STATUS 1000h or 1002h; see POOLINIT.C, HPALLOCH.C, HPFREEHB.C).
   (BCC.EXE's heap also calls it with a status for a retry, and for swap,
   EMS and extended-memory I/O errors; CPP.EXE's does not.)  This handler
   does not look at the status: it frees the name pool and the hash-chain
   pool to make room for the message and stops the program with "Out of
   memory": an error and exit(1) while SESSION_PHASE is 0, else a fatal
   error.  It never returns to the heap normally. */
extern unsigned int NAME_POOL_SEG,HASH_CHAIN_LINK_SEG,SESSION_PHASE;
extern unsigned int far pascal FREE_HANDLE_BLOCK(unsigned int far *);
extern void far cdecl REPORT_FATAL(int,...);
/* CPP.EXE's start-up module exports a cdecl exit; its argument pop is shared with REPORT_FATAL's
   (the jmp lands on pop cx). BCC calls a pascal EXIT. */
/* In BCC.EXE the hook's callers push the status and a domain word; CPP.EXE's
   callers push nothing.  Neither parameter is read here, and the handler
   does not return normally. */
/* link: OUT_OF_MEMORY_HANDLER is not static here: other files call it (CPP.EXE has no overlay stubs to reach a static). */
void far cdecl OUT_OF_MEMORY_HANDLER(unsigned int status,unsigned int domain)
{
    FREE_HANDLE_BLOCK(&NAME_POOL_SEG);
    FREE_HANDLE_BLOCK(&HASH_CHAIN_LINK_SEG);
    if(SESSION_PHASE==0) {
        OPTION_ERROR_LIMIT=0;
        REPORT_ERROR(MSG_OUT_MEMORY);
        exit(1);
    } else REPORT_FATAL(MSG_OUT_MEMORY);
}
