/* target: TL_HPDISP */
/* opts: -mm -G -O -Z -p -r- -a -1 -B */
/* Role: far-memory heap: RH_HEAP_DISPATCH calls a bank's operation, RH_UPDATE_NODE_ADDRESS
   reports a node's address, BCC_POOL_RESOLVE_WORD finds a handle's node and bank. Entry
   points: RH_HEAP_DISPATCH, RH_UPDATE_NODE_ADDRESS, BCC_POOL_RESOLVE_WORD. */
/* Overview: the three low-level links between handles, nodes and banks (see
   HEAPMAIN.C's overview), used all over the heap.  A handle word is either a
   block's segment (bank 0, block in conventional memory) or a descriptor
   index (any bank).  RH_UPDATE_NODE_ADDRESS writes a node's current handle
   into the owner's word; BCC_POOL_RESOLVE_WORD reads a handle back into a
   bank number and a node offset valid in that bank's DS; RH_HEAP_DISPATCH
   calls a hook of another bank and returns to the caller's bank.  The
   detailed notes follow. */
/* TLINKX.OVY, image 0EA59..0EC21: three small heap helpers, BC 2.0 C with
   register pseudo-variables and inline asm (the run-time's .CAS style),
   built with -1 (186 code: enter/leave, shl by immediate).
   -a word-aligns the dispatcher's jump table with a 0 byte, as the original.
   RH_HEAP_DISPATCH(bank, operation, first, second), cdecl: calls one of the
     hooks of descriptor bank `bank' (0: +26h, 1: +28h, which takes a node,
     2 and 3: the (node, 32-bit key) hooks +2Ch and +2Eh) with that bank in
     DS, and returns the hook's result for 0 and 1, else 0.  A bank whose
     segment is 0 returns 0 without calling anything.  DS is put back to the
     caller's bank (ACTIVE_HEAP.bank_number at entry) or left at DGROUP.  Cases 2
     and 3 set result=0 themselves; BCC tail-merges those stores.
     TLINKX's dispatcher is TLINK.EXE's C (all four hooks called from C) with
     BCCX's 32-bit key: it has none of BCCX's HEAP_SAVED_TOP_KEY save/restore
     or bank 0/1 store, so the body is short and needs none of BCCX's inline
     asm hook calls (the bank-0 test is a plain je).
   RH_UPDATE_NODE_ADDRESS and BCC_POOL_RESOLVE_WORD are BCCX.OVY's
     protected-mode (LDT selector) versions, unchanged but for the two words
     of the program's DGROUP read through ES: the LDT alias at 03CCh and the
     descriptor shadow table at 03D0h (BCCX: 0714h and 0718h).  TLINK.EXE's
     real-mode versions (segment/paragraph handles) do not apply.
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
    result=0;
    /* Remember the caller's bank (FFh: the caller was in DGROUP). */
    caller=0xFF;
    if((_AX=_DS)!=FP_SEG(&SWAP_GROW_FILE_ALLOWED)) {
        caller=ACTIVE_HEAP.bank_number;
        _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    }
    if(HEAP_DESCRIPTOR_SEGMENTS[bank]) {
        _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
        switch(operation) {
        case 0: result=ACTIVE_HEAP.hook_22(first); goto restore;
        case 1: result=ACTIVE_HEAP.hook_24((HeapNode near *)first); goto restore;
        case 2: ACTIVE_HEAP.hook_28((HeapNode near *)first,second); result=0; goto restore;
        case 3: ACTIVE_HEAP.hook_2a((HeapNode near *)first,second); result=0; goto restore;
        }
        result=0;
    }
restore:
    _DS=FP_SEG(&SWAP_GROW_FILE_ALLOWED);
    if(caller!=0xFF) _DS=HEAP_DESCRIPTOR_SEGMENTS[caller];
    return result;
}

/* Protected mode: the last two functions were rewritten for LDT selectors.  A handle is a
   selector (1000h or more: LDT offset, low bits 7) or a raw index (below 1000h) that stands
   for the selector index*8+1007h.  The descriptor shadow table (program DS:03D0h alias) has
   an 8-byte record per selector: the bank (low bits) with 8000h set, and the node offset at
   +6. */
extern unsigned int near pascal PM_ALLOC_SELECTOR(HeapNode near *node);
struct HeapOutputPmView {
    unsigned char preceding_observed_fields[0x12];
    unsigned int far *output;
};
extern unsigned int near DESCRIPTOR_SHADOW_ALIAS;   /* program DS:03D0h: descriptor shadow table
                                                       (03CCh is the LDT alias, read through ES) */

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
        handle=PM_ALLOC_SELECTOR(node);
        selector=handle;
    } else {
        selector=handle=*((struct HeapOutputPmView near *)node)->output;
        if(handle<0x1000) selector=handle*8+0x1007;
    }
    if(mode&2) {
        _ES=ACTIVE_HEAP.program_segment;
        _ES=*(unsigned int far *)MK_FP(_ES,0x3cc);
        *(unsigned char far *)MK_FP(_ES,(selector&0xFFF8)+5)&=0x7F;
        if(!(node->flags&0x400)) handle=(selector-0x1007)>>3;
    } else if(mode&4) {
        handle=selector;
        asm mov es,word ptr DGROUP:ACTIVE_HEAP.program_segment;
        asm mov es,word ptr es:[3CCh];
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
    _ES=*(unsigned int far *)MK_FP(_ES,0x3d0);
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
