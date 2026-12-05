/* target: TL_HEAPMAIN */
/* opts: -mm -G -O -Z -p -r- -B -1 */
/* Role: far-memory heap (TLINKX.OVY, protected mode): the main heap set-up
   (INIT_MAIN_HEAP), bank 0's hooks (CONV_FIND_FREE_NODE and the block moves),
   HANDLE_ITEM_POINTER, RH_ROUND_REQUEST and the LDT selector helpers
   (SET_NODE_DESCRIPTOR, SET_SELECTOR_BASE, MAP_SCRATCH_SELECTOR(_2),
   ALLOC_DESCRIPTOR, FREE_DESCRIPTOR).

   TLINKX's file is BCCX.OVY's protected-mode HEAPMAIN (pm/src/heap) cut down
   to TLINK's heap (tlink/src/heap): five banks (0 conventional, 2 EMS, 3 XMS,
   4 the empty bank; no swap file), so
   - no PIN_SEGMENT/UNPIN_SEGMENT, no swap-file bank (SWAP_*, INIT_SWAP_BANK,
     START_SWAP_BANK) and no PM_LINK_CODE_ALIAS;
   - the bank records are 40h bytes (BCCX's 50h): the block moves rebase four
     record selectors 40h apart, INIT_MAIN_HEAP gives five records selectors;
   - descriptor entries are 18h bytes from 140h (BCCX's 1Ah from 1E0h);
   - INIT_MAIN_HEAP has no second memory block for a bank 1, does not clear
     the LDT itself and keeps the LDT limit the extender reports, and calls
     INIT_BANK without BCCX's PM_BANK0_FINISH.
   The helpers keep the names other TLINKX sources call them by; BCCX's names
   are PM_SET_NODE_LIMIT (SET_NODE_DESCRIPTOR), PM_SET_BASE
   (SET_SELECTOR_BASE), PM_TEMP_SELECTOR_A/B (MAP_SCRATCH_SELECTOR(_2)),
   PM_ALLOC_SELECTOR (ALLOC_DESCRIPTOR), PM_FREE_SELECTOR (FREE_DESCRIPTOR).
   As in BCCX the helpers and the set-up are hand assembly written as asm
   statements.  For the heap model see pm/src/heap/HEAPMAIN.C and
   tlink/src/heap/HEAPMAIN.C: keys and sizes are 32-bit linear addresses and
   byte counts, a node is 18h bytes, a used node's output pointer is at +12h,
   and a block is reached through its LDT selector. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int near pascal BCC_POOL_RESOLVE_WORD(unsigned int handle,
    unsigned int far *offset);
/* The output pointer at +12h (protected mode) as two words (INIT_MAIN_HEAP sets them apart). */
struct PmOutputWords {
    unsigned char preceding_observed_fields[0x12];
    unsigned int offset,segment;
};
typedef struct HeapDescriptor HeapDescriptor;
struct HeapDescriptor {     /* as in HPDESC.C: 24-byte descriptor-bank entry (TLINKX) */
    unsigned char leading_fields[0x14];
    HeapDescriptor near *next_free;
    unsigned char trailing_fields[2];
};
extern void near pascal INIT_BANK(unsigned long first_key,unsigned long size,
    int bank,unsigned int unit_mask);
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
extern unsigned int near pascal RH_NEWPAGE(void);
#include "RHHOOK.H"
extern HeapNode near * near pascal GATHER_FREE_AT_HIGH_END(unsigned long needed,
    HeapNode near *stop,HeapNode near *start);

/* Protected mode: a used node's far output pointer is at +12h (the words that
   hold previous_free/next_free in a free node), not at +0Eh as in BCC.EXE. */
struct PmOutputNodeView {
    unsigned char preceding_observed_fields[0x12];
    unsigned int far *output;
};

/* Return the output pointer of the node behind handle: the far address of
   the word where the heap keeps that block's handle (the owner's handle word
   or a heap item).  DS is switched to the node's bank only for the lookup;
   _loadds restores it. */
unsigned int far * far pascal _loadds HANDLE_ITEM_POINTER(unsigned int handle)
{
    unsigned int node_offset;
    int bank;
    bank=BCC_POOL_RESOLVE_WORD(handle,(unsigned int far *)&node_offset);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    return ((struct PmOutputNodeView near *)node_offset)->output;
}

/* Bank 0's hook_26: find a free node of at least size bytes (32-bit in
   protected mode).  No free node gives 0; a single free node is returned when
   big enough; otherwise the movable blocks are compacted to gather the free
   space at the high end (GATHER_FREE_AT_HIGH_END from end back to head),
   which returns the gathered node or 0. */
HeapNode near * near pascal CONV_FIND_FREE_NODE(unsigned long size)
{
    HeapNode near *node;
    if((node=ACTIVE_HEAP.free_head->next_free)==ACTIVE_HEAP.free_head) return 0;
    if(node->next_free==ACTIVE_HEAP.free_head) {
        if(node->size>=size) return node;
        return 0;
    }
    return GATHER_FREE_AT_HIGH_END(size,ACTIVE_HEAP.head,ACTIVE_HEAP.end);
}

/* Protected mode only: program-DS words of the descriptor (selector) manager.
   The heap addresses memory through LDT selectors instead of real-mode
   segments: a block's key is a 32-bit linear base, and selectors are made on
   demand from it.  Selector values are LDT offsets (low three bits 7 = LDT,
   RPL 3); a selector below 1000h is a raw index kept as index*8+1007h. */
extern unsigned int PM_TEMP_SEL_A;          /* program DS:03C6 */
extern unsigned int PM_TEMP_SEL_B;          /* program DS:03C8 */
extern void far *PM_LDT_POINTER;            /* program DS:03CA, LDT selector at 03CC */
extern unsigned int PM_SEL_FREE_LIST;       /* program DS:05E6: first free LDT slot */
extern unsigned int PM_SEL_FREE_COUNT;      /* program DS:05EA */

/* Round a request in bytes up to the active bank's unit (field8 holds unit-1,
   a mask), at least one unit.  Protected mode: returns DX:AX, the 32-bit
   result, because the add can carry out of 16 bits (fall-off-end: the value
   is left in DX:AX). */
unsigned long near pascal RH_ROUND_REQUEST(unsigned int request)
{
    asm mov ax,request;
    asm xor dx,dx;
    asm add ax,0FFFFh;
    asm cmc;
    asm adc ax,1;
    asm mov bx,word ptr DGROUP:ACTIVE_HEAP.round_mask;
    asm add ax,bx;
    asm adc dx,0;
    asm not bx;
    asm and ax,bx;
}

/* Toggle bit 8 of the flag byte at +9 in bank 1's record (if bank 1 is set up;
   TLINK's heap never sets up bank 1, so this is dead code kept from BCCX). */
void near pascal PM_TOGGLE_BANK1_FLAG(void)
{
    asm mov cx,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS+2;
    asm jcxz toggle_done;
    asm mov es,cx;
    asm xor byte ptr es:[9],8;
toggle_done: ;
}

/* Calls itself forever; nothing is known to call it (one of several such
   stubs, probably placeholders kept from Borland's source). */
void near pascal RH_SELF_CALL_BEFORE_MOVES(void)
{
    RH_SELF_CALL_BEFORE_MOVES();
}

void near pascal PM_NOP_STUB(void)
{
}

/* Set the limit and access byte of the selector of a node's block.  The
   limit is field8-1 (FFFFh when field8 is FFFFh); a node with no size gets
   limit 0 and access F7h, others FFh.  A handle below 1000h is a raw index,
   turned into a selector first. */
void near pascal SET_NODE_DESCRIPTOR(HeapNode near *node)
{
    asm mov bx,node;
    asm mov cx,[bx+0Ch];
    asm les bx,dword ptr [bx+12h];
    asm mov bx,es:[bx];
    asm mov dl,0F7h;
    asm jcxz limit_zero;
    asm mov dl,0FFh;
    asm add cx,1;
    asm cmc;
    asm sbb cx,1;
limit_zero:
    asm cmp bx,1000h;
    asm jae limit_sel;
    asm shl bx,3;
    asm add bx,1007h;
limit_sel:
    asm and bx,0FFF8h;
    asm push ds;
    asm mov ds,word ptr DGROUP:ACTIVE_HEAP.program_segment;
    asm mov es,word ptr DGROUP:PM_LDT_POINTER+2;
    asm and byte ptr es:[bx+5],dl;
    asm mov es:[bx],cx;
    asm pop ds;
}

/* Toggle bit 8 of the access byte of the selector in BX. */
void near pascal PM_TOGGLE_SELECTOR_BIT(void)
{
    asm mov es,word ptr cs:HEAP_PROGRAM_DS;
    asm mov es,word ptr es:PM_LDT_POINTER+2;
    asm and bx,0FFF8h;
    asm xor byte ptr es:[bx+5],8;
}

/* Set the base of the selector in BX to DX:AX; BX is preserved. */
void near pascal SET_SELECTOR_BASE(void)
{
    asm push ds;
    asm mov cx,DGROUP;
    asm mov ds,cx;
    asm mov es,word ptr DGROUP:PM_LDT_POINTER+2;
    asm mov cx,bx;
    asm and bx,0FFF8h;
    asm mov es:[bx+2],ax;
    asm mov es:[bx+4],dl;
    asm mov bx,cx;
    asm pop ds;
}

/* Get the base of the selector in BX into DX:AX; BX is preserved. */
void near pascal PM_GET_BASE(void)
{
    asm push ds;
    asm mov cx,DGROUP;
    asm mov ds,cx;
    asm mov es,word ptr DGROUP:PM_LDT_POINTER+2;
    asm mov cx,bx;
    asm and bx,0FFF8h;
    asm xor dx,dx;
    asm mov ax,es:[bx+2];
    asm mov dl,es:[bx+4];
    asm mov bx,cx;
    asm pop ds;
}

/* Point the first temporary selector at base DX:AX and return it in AX. */
void near pascal MAP_SCRATCH_SELECTOR(void)
{
    asm mov bx,DGROUP;
    asm mov es,bx;
    asm mov bx,es:[offset DGROUP:PM_TEMP_SEL_A];
    asm push bx;
    asm mov es,word ptr es:PM_LDT_POINTER+2;
    asm and bx,0FFF8h;
    asm mov es:[bx+2],ax;
    asm mov es:[bx+4],dl;
    asm pop ax;
}

/* As MAP_SCRATCH_SELECTOR, for the second temporary selector. */
void near pascal MAP_SCRATCH_SELECTOR_2(void)
{
    asm mov bx,DGROUP;
    asm mov es,bx;
    asm mov bx,es:[offset DGROUP:PM_TEMP_SEL_B];
    asm push bx;
    asm mov es,word ptr es:PM_LDT_POINTER+2;
    asm and bx,0FFF8h;
    asm mov es:[bx+2],ax;
    asm mov es:[bx+4],dl;
    asm pop ax;
}

/* Take a free LDT slot (breakpoint when none is left) and fill it for the
   node's block: base = the node's key, limit field8-1, access F2h (data), or
   FAh (code) when the node has flag 200h.  Returns the selector (slot | 7). */
unsigned int near pascal ALLOC_DESCRIPTOR(HeapNode near *node)
{
    asm push ds;
    asm mov ds,word ptr DGROUP:ACTIVE_HEAP.program_segment;
    asm mov bx,word ptr DGROUP:PM_SEL_FREE_LIST;
    asm or bx,bx;
    asm jne slot_ok;
    asm int 3;
    asm int 0;
slot_ok:
    asm dec word ptr DGROUP:PM_SEL_FREE_COUNT;
    asm mov es,word ptr DGROUP:PM_LDT_POINTER+2;
    asm mov ax,es:[bx+2];
    asm mov word ptr DGROUP:PM_SEL_FREE_LIST,ax;
    asm pop ds;
    asm push si;
    asm mov si,node;
    asm mov ax,[si];
    asm mov dx,[si+2];
    asm mov word ptr es:[bx+6],0;
    asm mov es:[bx+2],ax;
    asm mov es:[bx+4],dl;
    asm mov cx,[si+0Ch];
    asm mov al,0F7h;
    asm jcxz alloc_limit0;
    asm add cx,1;
    asm cmc;
    asm sbb cx,1;
    asm mov al,0FFh;
alloc_limit0:
    asm mov es:[bx+5],al;
    asm mov es:[bx],cx;
    asm mov al,0F2h;
    asm test word ptr [si+0Eh],200h;
    asm je alloc_data;
    asm mov al,0FAh;
alloc_data:
    asm and es:[bx+5],al;
    asm pop si;
    asm mov ax,bx;
    asm or ax,7;
}

/* Give a selector back to the free LDT slots (a raw index below 1000h is
   turned into a selector first). */
void near pascal FREE_DESCRIPTOR(unsigned int selector)
{
    asm mov bx,selector;
    asm cmp bx,1000h;
    asm jae free_sel;
    asm shl bx,3;
    asm add bx,1007h;
free_sel:
    asm push ds;
    asm mov ds,word ptr DGROUP:ACTIVE_HEAP.program_segment;
    asm inc word ptr DGROUP:PM_SEL_FREE_COUNT;
    asm mov es,word ptr DGROUP:PM_LDT_POINTER+2;
    asm and bx,0FFF8h;
    asm mov ax,word ptr DGROUP:PM_SEL_FREE_LIST;
    asm mov es:[bx+2],ax;
    asm mov word ptr DGROUP:PM_SEL_FREE_LIST,bx;
    asm pop ds;
}

/* Block moves installed as the heap's move hooks (INIT_MAIN_HEAP): copy the
   node's field8 bytes from its selector to target (a 32-bit linear base),
   forwards.  On a 386 INIT_MAIN_HEAP patches the jmp at move_up_386 (and
   move_down_386, copy_386, copyback_386) to two nops, so the copy runs in
   dwords.  Protected mode: the source selector is the one named by the
   node's handle (or a temporary selector on the node's key when the node is
   tagged, flag 800h), the target is reached through a temporary selector,
   and afterwards the node's key becomes target, the base of its own
   selector is moved there, and, for the descriptor block in bank 0, the four
   other banks' record selectors are rebased 40h apart (BCCX: five, 50h). */
void near pascal RH_MOVE_BLOCK_UP(HeapNode near *node,unsigned long target)
{
    asm push ds;
    asm mov di,node;
    asm mov cx,[di+0Ch];
    asm les si,dword ptr [di+12h];
    asm push word ptr es:[si];
    asm test word ptr [di+0Eh],800h;
    asm je up_own;
    asm mov ax,[di];
    asm mov dx,[di+2];
    asm call MAP_SCRATCH_SELECTOR_2;
    asm mov ds,ax;
    asm jmp short up_src;
up_own:
    asm mov ds,es:[si];
up_src:
    asm jcxz up_done;
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call MAP_SCRATCH_SELECTOR;
    asm mov es,ax;
    asm xor si,si;
    asm xor di,di;
    asm cld;
    asm add cx,1;
    asm dec cx;
    asm adc cx,0;
    asm rcr cx,1;
    asm move_up_386 label near;
    asm jmp short up_words;
    asm pushf;
    asm shr cx,1;
    asm .386;
    asm rep movsd;
    asm .186;
    asm rcl cx,1;
    asm popf;
up_words:
    asm rep movsw;
    asm jae up_done;
    asm movsb;
up_done:
    asm pop bx;
    asm cmp bx,1000h;
    asm jae up_sel;
    asm shl bx,3;
    asm add bx,1007h;
up_sel:
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call SET_SELECTOR_BASE;
    asm pop ds;
    asm mov di,node;
    asm mov [di],ax;
    asm mov [di+2],dx;
    asm cmp byte ptr DGROUP:ACTIVE_HEAP.field4,1;
    asm je up_end;
    asm mov bx,node;
    asm cmp bx,word ptr DGROUP:ACTIVE_HEAP.descriptor_block;
    asm jne up_end;
    asm mov cx,4;
    asm mov bx,ds;
up_bank:
    asm add bx,8;
    asm add ax,40h;
    asm adc dl,0;
    asm push cx;
    asm call SET_SELECTOR_BASE;
    asm pop cx;
    asm loop up_bank;
up_end: ;
}

/* Bank 0's move_node_2e: as RH_MOVE_BLOCK_UP, copying from the last byte
   down (std), for a move to a higher address that may overlap. */
void near pascal RH_MOVE_BLOCK_DOWN(HeapNode near *node,unsigned long target)
{
    asm push ds;
    asm mov di,node;
    asm mov cx,[di+0Ch];
    asm les si,dword ptr [di+12h];
    asm push word ptr es:[si];
    asm test word ptr [di+0Eh],800h;
    asm je down_own;
    asm mov ax,[di];
    asm mov dx,[di+2];
    asm call MAP_SCRATCH_SELECTOR_2;
    asm mov ds,ax;
    asm jmp short down_src;
down_own:
    asm mov ds,es:[si];
down_src:
    asm jcxz down_done;
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call MAP_SCRATCH_SELECTOR;
    asm mov es,ax;
    asm add cx,1;
    asm dec cx;
    asm adc cx,0;
    asm mov si,cx;
    asm dec si;
    asm mov di,si;
    asm std;
    asm rcr cx,1;
    asm jae down_even;
    asm movsb;
down_even:
    asm dec si;
    asm move_down_386 label near;
    asm jmp short down_words;
    asm shr cx,1;
    asm jae down_odd;
    asm mov di,si;
    asm movsw;
down_odd:
    asm dec si;
    asm dec si;
    asm mov di,si;
    asm .386;
    asm rep movsd;
    asm .186;
    asm jmp short down_cld;
down_words:
    asm mov di,si;
    asm rep movsw;
down_cld:
    asm cld;
down_done:
    asm pop bx;
    asm cmp bx,1000h;
    asm jae down_sel;
    asm shl bx,3;
    asm add bx,1007h;
down_sel:
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call SET_SELECTOR_BASE;
    asm pop ds;
    asm mov di,node;
    asm mov [di],ax;
    asm mov [di+2],dx;
    asm cmp byte ptr DGROUP:ACTIVE_HEAP.field4,1;
    asm je down_end;
    asm mov bx,node;
    asm cmp bx,word ptr DGROUP:ACTIVE_HEAP.descriptor_block;
    asm jne down_end;
    asm mov cx,4;
    asm mov bx,ds;
down_bank:
    asm add bx,8;
    asm add ax,40h;
    asm adc dl,0;
    asm push cx;
    asm call SET_SELECTOR_BASE;
    asm pop cx;
    asm loop down_bank;
down_end: ;
}

/* Bank 0's hook_2a: copy the block to target without relocating it. */
void near pascal RH_COPY_BLOCK(HeapNode near *node,unsigned long target)
{
    asm push ds;
    asm mov di,node;
    asm mov cx,[di+0Ch];
    asm jcxz copy_end;
    asm les si,dword ptr [di+12h];
    asm test word ptr [di+0Eh],800h;
    asm je copy_own;
    asm mov ax,[di];
    asm mov dx,[di+2];
    asm call MAP_SCRATCH_SELECTOR_2;
    asm mov ds,ax;
    asm jmp short copy_src;
copy_own:
    asm mov ds,es:[si];
copy_src:
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call MAP_SCRATCH_SELECTOR;
    asm mov es,ax;
    asm xor si,si;
    asm xor di,di;
    asm cld;
    asm add cx,1;
    asm dec cx;
    asm adc cx,0;
    asm rcr cx,1;
    asm copy_386 label near;
    asm jmp short copy_words;
    asm pushf;
    asm shr cx,1;
    asm .386;
    asm rep movsd;
    asm .186;
    asm rcl cx,1;
    asm popf;
copy_words:
    asm rep movsw;
    asm jae copy_end;
    asm movsb;
copy_end:
    asm pop ds;
}

/* The reverse of RH_COPY_BLOCK: copy from the block at target back into the
   node's block (move_node hook of the bank that keeps the data elsewhere). */
void near pascal RH_COPY_BLOCK_BACK(HeapNode near *node,unsigned long target)
{
    asm push ds;
    asm mov di,node;
    asm mov cx,[di+0Ch];
    asm jcxz back_end;
    asm mov ax,[di];
    asm mov dx,[di+2];
    asm call MAP_SCRATCH_SELECTOR;
    asm push ax;
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call MAP_SCRATCH_SELECTOR_2;
    asm mov ds,ax;
    asm pop es;
    asm xor si,si;
    asm xor di,di;
    asm cld;
    asm add cx,1;
    asm dec cx;
    asm adc cx,0;
    asm rcr cx,1;
    asm copyback_386 label near;
    asm jmp short back_words;
    asm pushf;
    asm shr cx,1;
    asm .386;
    asm rep movsd;
    asm .186;
    asm rcl cx,1;
    asm popf;
back_words:
    asm rep movsw;
    asm jae back_end;
    asm movsb;
back_end:
    asm pop ds;
}

/* Protected mode: program-DS words and a code-segment word used by the
   set-up (see ALLOC_DESCRIPTOR above). */
extern void far *PM_LDT_ALIAS_POINTER;      /* program DS:03CE, alias selector at 03D0 */
extern unsigned int PM_SEL_LIMIT;           /* program DS:05E8 */
extern unsigned int PM_SEL_FIRST;           /* program DS:05EC */
extern unsigned int far CODE_ALIAS_SELECTOR;    /* code word, writable alias of the code */

/* Heap set-up in protected mode, through the DOS extender (INT 21h, AH=EDh
   and AX=E8xxh..E5xxh services): extent_handle names the memory block for
   the heap (CX = its size in 8-byte units; 0 means there is none, 1000h).
   unused is the second word RHINIT.C passes (TLINK's end_seg); TLINKX never
   reads it.  The extender gives a writable alias of the code and the LDT; on
   a 386 the four word-copy jmps in the block moves are patched to nops.
   Then the free LDT slots are chained, the five bank records are given
   selectors 40h bytes apart, the descriptor bank (descriptors entries from
   140h, 18h bytes each) is cleared and chained, INIT_BANK builds bank 0, the
   first allocation becomes the locked descriptor block, the move hooks are
   installed and the first page is made.  Returns 0, 1000h or 1002h. */
unsigned int near pascal INIT_MAIN_HEAP(unsigned int extent_handle,
    unsigned int unused,int descriptors,unsigned int count)
{
    HeapDescriptor near *entry;
    HeapDescriptor near *end;
    end=(HeapDescriptor near *)(descriptors*sizeof(HeapDescriptor)+0x140);
    _BX=extent_handle;
    _AH=0xed;
    geninterrupt(0x21);
    if(_CX==0) return 0x1000;
    asm mov bx,cs;
    _AH=0xed;
    geninterrupt(0x21);
    asm push ds;
    asm mov ax,cs;
    asm mov ds,ax;
    asm xor si,si;
    asm mov bx,si;
    asm mov ax,0E801h;
    asm int 21h;
    asm pop ds;
    asm jae code_ok;
    asm mov ax,1002h;
    asm jmp init_end;
code_ok:
    asm mov bx,ax;
    asm mov ax,0E902h;
    asm int 21h;
    asm mov es,bx;
    asm mov word ptr es:CODE_ALIAS_SELECTOR,bx;
    asm cmp byte ptr DGROUP:HEAP_CPU_TYPE,3;
    asm jne no_386;
    asm mov ax,9090h;           /* nop nop over the four word-copy jmps */
    asm mov es,word ptr cs:CODE_ALIAS_SELECTOR;
    asm mov word ptr es:move_up_386,ax;
    asm mov word ptr es:move_down_386,ax;
    asm mov word ptr es:copy_386,ax;
    asm mov word ptr es:copyback_386,ax;
no_386:
    asm push ds;
    asm push ds;
    asm push ds;
    asm mov ax,0E503h;
    asm int 21h;
    asm pop ds;
    asm mov word ptr DGROUP:PM_LDT_POINTER+2,ax;
    asm mov word ptr DGROUP:PM_LDT_ALIAS_POINTER+2,bx;
    asm shl cx,3;
    asm add cx,80h;
    asm cmp cx,1000h;
    asm jae ldt_big;
    asm mov cx,1000h;
ldt_big:
    asm mov word ptr DGROUP:PM_SEL_FIRST,cx;
    asm mov di,cx;
    asm or di,7;
    asm mov word ptr DGROUP:PM_TEMP_SEL_A,di;
    asm add di,8;
    asm mov word ptr DGROUP:PM_TEMP_SEL_B,di;
    asm add cx,60h;
    asm mov word ptr DGROUP:PM_SEL_FREE_LIST,cx;
    asm shl dx,3;
    asm mov word ptr DGROUP:PM_SEL_LIMIT,dx;
    /* chain the free LDT slots through the +2 word of each entry through the
       LDT (ds = LDT selector), and mark the same slots in the alias (ds = bx) */
    asm mov ds,ax;
    asm mov di,cx;
chain_slots:
    asm lea ax,[di+8];
    asm mov [di+2],ax;
    asm mov di,ax;
    asm cmp di,dx;
    asm jb chain_slots;
    asm mov word ptr [di-6],0;
    asm mov ds,bx;
    asm mov di,cx;
    asm sub di,60h;
clear_slots:
    asm mov word ptr [di],8000h;
    asm add di,8;
    asm cmp di,dx;
    asm jb clear_slots;
    asm pop ds;
    asm sub dx,cx;
    asm shr dx,3;
    asm mov word ptr DGROUP:PM_SEL_FREE_COUNT,dx;
    asm mov ax,word ptr DGROUP:PM_TEMP_SEL_A;
    asm and ax,0FFF8h;
    asm mov word ptr DGROUP:PM_LDT_POINTER,ax;
    asm les bx,dword ptr DGROUP:PM_LDT_POINTER;
    asm mov word ptr es:[bx],0FFFFh;
    asm mov byte ptr es:[bx+5],0F2h;
    asm mov word ptr es:[bx+6],0;
    asm mov ax,word ptr DGROUP:PM_TEMP_SEL_B;
    asm and ax,0FFF8h;
    asm mov word ptr DGROUP:PM_LDT_POINTER,ax;
    asm les bx,dword ptr DGROUP:PM_LDT_POINTER;
    asm mov word ptr es:[bx],0FFFFh;
    asm mov byte ptr es:[bx+5],0F2h;
    asm mov word ptr es:[bx+6],0;
    asm mov word ptr DGROUP:PM_LDT_POINTER,0;
    _BX=extent_handle;
    _AH=0xed;
    geninterrupt(0x21);
    /* arguments of INIT_BANK(base SI:BX, size CX:DX, bank 0, mask 3), pushed
       here and used by the call below */
    asm push si;
    asm push bx;
    asm push cx;
    asm push dx;
    asm push 0;
    asm push 3;
    asm mov dx,si;
    asm mov ax,bx;
    asm mov bx,word ptr DGROUP:PM_TEMP_SEL_A;
    asm add bx,30h;
    asm mov cx,5;
    asm mov word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS,bx;
    asm mov es,word ptr DGROUP:PM_LDT_POINTER+2;
    asm and bx,0FFF8h;
bank_records:
    asm mov word ptr es:[bx+6],0;
    asm mov es:[bx+2],ax;
    asm mov es:[bx+4],dl;
    asm mov word ptr es:[bx],0FFFFh;
    asm mov byte ptr es:[bx+5],0F2h;
    asm add bx,8;
    asm add ax,40h;
    asm adc dl,0;
    asm loop bank_records;
    asm mov es,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS;
    asm xor di,di;
    asm mov ax,di;
    asm mov cx,end;
    asm shr cx,1;
    asm cld;
    asm rep stosw;
    asm mov ds,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS;
    /* The rep stosw above cleared the five bank records and the descriptor
       entries; chain all entries into the free-descriptor list. */
    ACTIVE_HEAP.descriptor_head=(HeapNode near *)(entry=(HeapDescriptor near *)0x140);
    for(;entry<end;entry++) entry->next_free=entry+1;
    entry--;
    entry->next_free=0;
    ACTIVE_HEAP.descriptor_count=descriptors;
    asm call INIT_BANK;
    ACTIVE_HEAP.field5=ACTIVE_HEAP.field5|6;
    ACTIVE_HEAP.descriptor_block=(HeapNode near *)(entry=(HeapDescriptor near *)
        HEAP_ALLOC_NODE((unsigned int)end));
    ((struct PmOutputWords near *)entry)->offset=FP_OFF(HEAP_DESCRIPTOR_SEGMENTS);
    asm mov word ptr [bx+14h],DGROUP;
    ((HeapNode near *)entry)->flags|=0x8000;
    RH_UPDATE_NODE_ADDRESS((HeapNode near *)entry,0);
    ACTIVE_HEAP.hook_28=RH_COPY_BLOCK_BACK;
    ACTIVE_HEAP.hook_2a=RH_COPY_BLOCK;
    ACTIVE_HEAP.move_node_2c=RH_MOVE_BLOCK_UP;
    ACTIVE_HEAP.move_node_2e=RH_MOVE_BLOCK_DOWN;
    ACTIVE_HEAP.hook_26=(HeapHook)CONV_FIND_FREE_NODE;
    ACTIVE_HEAP.page_size=count<0x20?0x20:count&0xfffc;
    ACTIVE_HEAP.page_segment=RH_NEWPAGE();
    asm pop ds;
    return 0;
init_end: ;
}

/* A far-called stub that takes three words and does nothing (but loads DS). */
void far pascal _loadds PM_FAR_NOP(unsigned long first,unsigned int second)
{
}

/* Calls itself forever; another uncalled stub like RH_SELF_CALL_BEFORE_MOVES. */
void near pascal RH_SELF_CALL_BEFORE_SWAP(void)
{
    RH_SELF_CALL_BEFORE_SWAP();
}
