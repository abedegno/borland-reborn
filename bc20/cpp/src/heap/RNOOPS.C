/* target: RNOOPS */
/* opts: -mm -G -O -Z -p -B -zCCODE2 -zACODE */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The null bank, from bcc's bc20/bcc/src/heap/RNOOPS.C (the two hooks) and INIT_DISCARD_BANK from
   its heap/EMSBANK.C, in BCC's order, with "CPP.EXE:" at the differences. One file here: the empty
   stubs that CPP.EXE has at 0x2536 (HPSTUBSW.C) and 0x2585 (HPSTUBEB.C) are files of their own, so
   INIT_DISCARD_BANK cannot be in the same file as the EMS bank code after 0x258A. Compiled by
   Borland C++ 2.0 through TASM (-B), not Turbo C 2.01 like HEAPMAIN.C: Turbo C 2.01 leaves out the
   push bp / mov bp,sp frame of a function without parameters or locals, and INIT_DISCARD_BANK has
   it.  */
/* Role: far-memory heap: the null bank and its do-nothing hooks. Entry points:
   DISCARD_BANK_NO_MOVE, DISCARD_BANK_NO_SPACE, INIT_DISCARD_BANK. */
/* Overview: the null bank's empty hooks (installed by INIT_DISCARD_BANK, which INIT_HEAP calls):
   that bank has no memory and only keeps the descriptors of discarded blocks, so writing a block
   into it, reading it out, moving it and finding free space there do nothing. Its allocate hook
   (NEW_DISCARDED_NODE) makes a bare node. (CPP.EXE's null bank is bank 4, BCC.EXE's bank 5; the
   BANK5_ names are BCC's. CPP.EXE has no swap-file bank.) */
#include "CPPHEAP.H"
/* The node hooks (+28h, +2Ah, +2Ch) take a near node and a word; the
   request hook (+26h) takes one word.  No caller uses a result. */
void near pascal DISCARD_BANK_NO_MOVE(struct HeapNode near *node,unsigned int value)
{
}
void near pascal DISCARD_BANK_NO_SPACE(unsigned int request)   /* Null bank hook taking one word: does nothing. */
{
}

/* From heap/EMSBANK.C: */
extern void near pascal INIT_BANK(unsigned int first_key,unsigned int size,
    int bank,unsigned int round_mask,unsigned int unit_size);
extern HeapNode near * near pascal NEW_DISCARDED_NODE(unsigned int request);
extern unsigned int near pascal RELEASE_DISCARDED_NODE(HeapNode near *node);

/* The null bank: an empty range (INIT_BANK with size 0) and no-op move hooks. CPP.EXE: the null
   bank is bank 4 (mov ax,4), BCC's bank 5. */
unsigned int near pascal INIT_DISCARD_BANK(void)
{
    asm push ds;
    INIT_BANK(0,0,4,0,0);
    ACTIVE_HEAP.allocate_node=(HeapWordHook)NEW_DISCARDED_NODE;
    ACTIVE_HEAP.release_node=RELEASE_DISCARDED_NODE;
    ACTIVE_HEAP.write_node=DISCARD_BANK_NO_MOVE;
    ACTIVE_HEAP.read_node=DISCARD_BANK_NO_MOVE;
    ACTIVE_HEAP.move_node_lower=DISCARD_BANK_NO_MOVE;
    ACTIVE_HEAP.find_free_node=(HeapHook)DISCARD_BANK_NO_SPACE;
    asm pop ds;
    return 0;
}
