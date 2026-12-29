/* target: PM_HPDISP */
/* opts: -mm -G -O -Z -p -r- -a -1 -B */
/* Role: far-memory heap: RH_HEAP_DISPATCH calls a bank's operation, RH_UPDATE_NODE_ADDRESS
   reports a node's address, BCC_POOL_RESOLVE_WORD finds a handle's node and bank. Entry
   points: RH_HEAP_DISPATCH, RH_UPDATE_NODE_ADDRESS, BCC_POOL_RESOLVE_WORD. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: the three low-level links between handles, nodes and banks (see
   HEAPMAIN.C's overview), used all over the heap.  A handle word is either a
   block's segment (bank 0, block in conventional memory) or a descriptor
   index (any bank).  RH_UPDATE_NODE_ADDRESS writes a node's current handle
   into the owner's word; BCC_POOL_RESOLVE_WORD reads a handle back into a
   bank number and a node offset valid in that bank's DS; RH_HEAP_DISPATCH
   calls a hook of another bank and returns to the caller's bank.  The
   detailed notes follow. */
/* CODE_2:2DDE..2F09: three small heap helpers, BC 2.0 C with register
   pseudo-variables and inline asm (written in the run-time's .CAS style).
   -a word-aligns the dispatcher's jump table with a 0 byte, as the original.
   RH_HEAP_DISPATCH(bank, operation, first, second), cdecl: calls one of the
     hooks of descriptor bank `bank' (0: +22h, 1: +24h, which takes a node,
     2 and 3: the (node, key) hooks +28h and +2Ah) with that bank in DS, and
     returns the hook's result for 0 and 1, else 0.  A bank whose segment is
     0 returns 0 without calling anything.  DS is put back to the caller's
     bank (ACTIVE_HEAP.bank_number at entry) or left at DGROUP.  Cases 2 and 3 set
     result=0 themselves; BCC tail-merges those stores into the original's
     jumps.  FP_SEG(&SWAP_GROW_FILE_ALLOWED) is DGROUP as an immediate.
   Protected mode (PM_HPDISP): second is a 32-bit key (pushed high word
     first); the dispatcher also saves DGROUP's HEAP_SAVED_TOP_KEY at entry,
     stores HEAP_DESCRIPTOR_SEGMENTS[bank] there for banks 0 and 1, and puts
     the saved word back at restore; the epilogue is `leave` (186 code, -1).
   In BCC.EXE, RH_UPDATE_NODE_ADDRESS(node, mode), pascal: stores the node's handle at
     its output pointer: with mode & 2 the descriptor index
     (node - ACTIVE_HEAP.descriptor_base) / 22, else the node's segment (its key),
     and then the node's offset at +0Eh of the paragraph below that segment.
   In BCC.EXE, BCC_POOL_RESOLVE_WORD(handle, far *offset), pascal: the reverse.  A handle
     of 1000h or more is a segment: its node offset is at +0Eh of the
     paragraph below, in bank 0.  A smaller handle indexes the 22-byte
     descriptors of bank 0 from 1E0h; byte +13h of the descriptor gives the
     bank (low 3 bits), whose offset is 50h less per bank.  Returns the bank
     (left in AX: documented fall-off-end) and stores the node offset.
   The register pseudo-variable reads are documented exceptions. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "DATA.H"
extern unsigned char far SWAP_GROW_FILE_ALLOWED;

/* Call hook `operation' (0 allocate, 1 release, 2 write in, 3 read out) of
   bank `bank' with that bank in DS; see the notes above. */
unsigned int near cdecl RH_HEAP_DISPATCH(unsigned int bank,unsigned int operation,
    unsigned int first,unsigned long second)
{
    unsigned int result;
    unsigned int caller;
    unsigned int saved_top;
    result=0;
    /* Remember the caller's bank (FFh: the caller was in DGROUP). */
    caller=0xFF;
    if((_AX=_DS)!=FP_SEG(&SWAP_GROW_FILE_ALLOWED)) {
        caller=ACTIVE_HEAP.bank_number;
        _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    }
    /* Protected mode only: the DGROUP word HEAP_SAVED_TOP_KEY is saved here and
       put back at restore.  Its address (06D8h here) is inferred from the
       layout: BCC.EXE has it at 06C4h and the PM build is 14h higher there.
       What the word means for the dispatcher is not known. */
    saved_top=HEAP_SAVED_TOP_KEY;
    if(HEAP_DESCRIPTOR_SEGMENTS[bank]) {
        /* Protected mode only: banks 0 and 1 leave their segment in that word
           while the hook runs. */
        if(bank==0 || bank==1) HEAP_SAVED_TOP_KEY=HEAP_DESCRIPTOR_SEGMENTS[bank];
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        /* Protected mode only: the hooks of operations 0, 2 and 3 are called with inline asm
           (push the arguments, call through the bank's table), as the original; this makes BCC
           count the body as long, so the bank-0 test is `jne +3; jmp short; nop' (TASM
           shortens the jmp) and the jump table is padded.  Operation 1 stays C. */
        switch(operation) {
        case 0: asm push word ptr first; asm call word ptr ds:[26h]; result=_AX; goto restore;
        case 1: result=ACTIVE_HEAP.hook_24((HeapNode near *)first); goto restore;
        case 2: asm push word ptr first; asm push word ptr second+2; asm push word ptr second; asm call word ptr ds:[2ch]; result=0; goto restore;
        case 3: asm push word ptr first; asm push word ptr second+2; asm push word ptr second; asm call word ptr ds:[2eh]; result=0; goto restore;
        }
        result=0;
    }
restore:
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    HEAP_SAVED_TOP_KEY=saved_top;
    if(caller!=0xFF) _DS=HEAP_DESCRIPTOR_SEGMENTS[caller];
    return result;
}

/* Protected mode: the last two functions were rewritten for LDT selectors.  A handle is a
   selector (1000h or more: LDT offset, low bits 7) or a raw index (below 1000h) that stands
   for the selector index*8+1007h.  The descriptor shadow table (program DS:0718h alias) has
   an 8-byte record per selector: the bank (low bits) with 8000h set, and the node offset at
   +6. */
extern unsigned int near pascal ALLOC_DESCRIPTOR(HeapNode near *node);
struct HeapOutputPmView {
    unsigned char preceding_observed_fields[0x12];
    unsigned int far *output;
};
/* words of the program's data segment, reached through ES, so BCC wants numbers: the aliases of the LDT and of
   the descriptor shadow table */
#ifdef BCX
#define LDT_ALIAS 0x2CDE
#define SHADOW_ALIAS 0x2CE2
#else
#define LDT_ALIAS 0x714
#define SHADOW_ALIAS 0x718
#endif
extern unsigned int near DESCRIPTOR_SHADOW_ALIAS;   /* program DS:0718h: descriptor shadow table
                                                       (LDT_ALIAS is read through ES) */

/* Under -B (TASM) BCC counts about 6 bytes per asm statement when it picks short or long
   jumps; the mode & 4 body is written as asm (a descriptor fill, in the run-time's style) so
   that its test is the original's `jne +3; jmp short; nop'.
   mode & 1: make the node's selector; mode & 2: release the selector's "in use" mark and
   hand back the raw index; mode & 4: fill in the selector's descriptor from the node.
   Stores the handle through the node's output pointer and notes bank and node in the
   shadow table. */
void near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,unsigned char mode)
{
    unsigned int handle;
    unsigned int selector;
    if(mode&1) {
        handle=ALLOC_DESCRIPTOR(node);
        selector=handle;
    } else {
        selector=handle=*((struct HeapOutputPmView near *)node)->output;
        if(handle<0x1000) selector=handle*8+0x1007;
    }
    if(mode&2) {
        _ES=ACTIVE_HEAP.program_segment;
        _ES=*(unsigned int far *)MK_FP(_ES,LDT_ALIAS);
        *(unsigned char far *)MK_FP(_ES,(selector&0xFFF8)+5)&=0x7F;
        if(!(node->flags&0x400)) handle=(selector-0x1007)>>3;
    } else if(mode&4) {
        handle=selector;
        asm mov es,word ptr DGROUP:ACTIVE_HEAP.program_segment;
        asm mov es,word ptr es:[LDT_ALIAS];
        asm mov bx,word ptr selector;
        asm and bx,0FFF8h;
        asm or byte ptr es:[bx+5],80h;
        asm push si;
        asm mov si,word ptr node;
        asm mov ax,word ptr [si];
        asm mov dx,word ptr [si+2];
        asm mov word ptr es:[bx+2],ax;
        asm mov byte ptr es:[bx+4],dl;
        asm mov cx,word ptr [si+0Ch];
        asm mov al,0F7h;
        asm jcxz no_size;
        asm add cx,1;
        asm cmc;
        asm sbb cx,1;
        asm mov al,0FFh;
    no_size:
        asm and byte ptr es:[bx+5],al;
        asm mov word ptr es:[bx],cx;
        asm pop si;
    }
    *((struct HeapOutputPmView near *)node)->output=handle;
    _ES=ACTIVE_HEAP.program_segment;
    _ES=*(unsigned int far *)MK_FP(_ES,SHADOW_ALIAS);
    _BX=selector;
    _BX&=0xFFF8;
    _AL=ACTIVE_HEAP.bank_number;
    _AH^=_AH;
    _AX|=0x8000;
    *(unsigned int far *)MK_FP(_ES,_BX)=_AX;
    *(unsigned int far *)MK_FP(_ES,_BX+6)=(unsigned int)node;
}

/* Documented exception: the bank is left in AX (_AX&=7) and the function falls off its end.
   Resolve a handle: store the node's offset through offset and return the bank (the
   low bits of its shadow record). */
unsigned int near pascal BCC_POOL_RESOLVE_WORD(unsigned int handle,unsigned int far *offset)
{
    if(handle<0x1000) handle=handle*8+0x1007;
    _ES=DESCRIPTOR_SHADOW_ALIAS;
    _BX=handle;
    _BX&=0xFFF8;
    _CX=*(unsigned int far *)MK_FP(_ES,_BX+6);
    _AX=*(unsigned int far *)MK_FP(_ES,_BX);
    _AX&=7;
    *offset=_CX;
}
