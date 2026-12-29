/* target: PM_HEAPMAIN */
/* opts: -mm -G -O -Z -p -r- -B -1 */
/* Role: far-memory heap: main heap set-up (INIT_MAIN_HEAP), conventional bank, swap-file
   bank, handle pointers, segment pinning and block moves. Entry points:
   HANDLE_ITEM_POINTER, PIN_SEGMENT, UNPIN_SEGMENT, CONV_FIND_FREE_NODE, RH_ROUND_REQUEST,
   RH_SELF_CALL_BEFORE_MOVES, MOVE_BLOCK_LOWER, MOVE_BLOCK_HIGHER (+11 more). Map of all
   sources: docs/SOURCE-MAP.md. */
/* Protected-mode build (BCCX.OVY) note: the overview below describes BCC.EXE's
   real-mode heap.  Here the same heap runs on LDT selectors obtained through
   the DOS extender: keys and sizes are 32-bit byte counts, a node is 18h
   bytes (descriptors 1Ah), a used node's output pointer sits at +12h, blocks
   are reached through temporary selectors (PM_TEMP_SELECTOR_A/B), pinning is
   a no-op, and the swap-bank compaction has no descriptor-block exchange.
   The helper routines and the set-up in this file are largely hand assembly
   written as asm statements, as in the real-mode build. */
/* Overview: this file sets up the far-memory heap that holds all of BCC's
   large data (record pools, buffers, overlay code), and holds the code of two of
   its banks: bank 0 (conventional memory) and the swap-file banks 1 and 2.
   It runs at start-up (INIT_HEAP in RHINIT.C calls INIT_MAIN_HEAP and, with a
   swap path, INIT_SWAP_BANK) and then whenever a block must be moved.

   The heap model, used by every file in src/heap:
   - Banks.  Memory is split into six banks: 0 conventional memory, 1 and 2 swap
     files, 3 EMS, 4 extended memory, 5 an empty bank that only keeps the
     descriptors of discarded blocks.  Each bank has a 50h-byte control record
     (struct HeapControl, always reached as ACTIVE_HEAP at DS:0).  The six
     records sit one after another at the start of bank 0's descriptor segment,
     so HEAP_DESCRIPTOR_SEGMENTS[bank] (in the program's DS) is that segment plus
     5 paragraphs per bank, or 0 when the bank is not set up.  Code selects a
     bank by loading DS with that word; HEAP_PROGRAM_DS (a word in CODE_2) gets
     the program's DS back.  Each bank has hooks in its record: +22h allocate,
     +24h release, +26h find or make free space, +28h write a block into the
     bank, +2Ah read a block out of it, +2Ch/+2Eh move a block within it.
   - Nodes (descriptors).  Every block, used or free, is described by a 22-byte
     HeapNode.  All nodes live in one table, from offset 1E0h in bank 0's
     descriptor segment (the descriptor block, itself a heap block); a bank n
     sees the same table n*50h bytes lower (ACTIVE_HEAP.bank_adjustment).
     key is where the block starts (a paragraph in bank 0, a unit number in the
     other banks), size its length in units, previous/next link the bank's
     nodes in address order between chain_head and chain_tail, request_size is the
     size asked for in bytes, owner_tag the owner tag, ring_slot the handle-ring
     slot, callback_index a registered callback index, bank_bits the bank.  Free nodes
     (flag NODE_FREE) are also on the free list (previous_free/next_free); in a used
     node those two words are instead the far "output" pointer at +0Eh.
   - Handles.  The owner of a block keeps one word, the handle, which the
     output pointer addresses.  The heap rewrites it whenever the block moves
     (RH_UPDATE_NODE_ADDRESS): it holds the block's segment (1000h or more)
     while the block is in conventional memory, else the node's index in the
     descriptor table.  RESOLVE_HANDLE (HPDISP.C) turns a handle back
     into a bank and node.  For a segment handle the node's offset is kept in
     the last word (+0Eh) of the paragraph just below the block.
   - Flags (HeapNode.flags): 4 free, 8 fixed at the low end, 10h fixed at the
     high end, 20h may be moved out to another bank, 40h may be discarded (to
     bank 5), 80h a copy held in another bank, 100h a discarded copy in bank 5,
     200h keep the other bank's copy when the block comes back, 400h counted
     in overlay_size (probably overlay code), 800h tagged, 1000h in the handle ring,
     2000h has a copy in another bank (bank in bank_bits>>3, node at +14h),
     4000h the handle is a heap item (HPGETITM.C), 8000h locked: never
     reclaimed or tagged (compaction may still move it).
   - Owner tags: see HPOWNTAG.C.  Handle ring and tagging: see HPRING.C.

   A bank's region holds, in address order: blocks fixed at the low end
   (before ACTIVE_HEAP.head), the movable area (head up to ACTIVE_HEAP.end,
   the only part that compaction moves and the free list covers), and blocks
   fixed at the high end (from end on).  In bank 0 the descriptor table is
   the first block made, locked but in the movable area.
   The move routines here are bank 0's move hooks; they copy with rep movsw
   (patched to movsd on a 386) and then rewrite the handle.  The swap-file
   hooks page blocks through the file in 512-byte units. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHOUT.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int near pascal RESOLVE_HANDLE(unsigned int handle,
    unsigned int far *offset);
extern unsigned long far pascal GET_MEMORY_LIMIT(void);
extern unsigned long far pascal SET_MEMORY_LIMIT(unsigned long bytes);
extern unsigned int far pascal CHANGE_HEAP_NODE_MODE(unsigned int mode,unsigned int mask,
    unsigned int far *handle,unsigned int size);
extern void far pascal OVR_PRELOAD_SEGMENT(unsigned int segment);
/* The output pointer at +12h (protected mode) as two words (INIT_MAIN_HEAP sets them apart). */
struct PmOutputWords {
    unsigned char preceding_observed_fields[0x12];
    unsigned int offset,segment;
};
/* Far call vector in CODE_2 at 445D (CALL_NODE_CALLBACK's), whose segment
   word is filled with CS at start-up. */
extern unsigned int far CALLBACK_TABLE_PTR_SEG;
typedef struct HeapDescriptor HeapDescriptor;
struct HeapDescriptor {     /* as in HPDESC.C: 26-byte descriptor-bank entry (protected mode) */
    unsigned char leading_fields[0x14];
    HeapDescriptor near *next_free;
    unsigned char trailing_fields[4];
};
extern unsigned int near pascal CALL_NODE_CALLBACK(HeapNode near *node,
    unsigned int operation,void far *metadata,unsigned int option);
extern void near pascal INIT_BANK(unsigned long first_key,unsigned long size,
    int bank,unsigned int unit_mask);
extern HeapNode near * near pascal HEAP_ALLOC_NODE(unsigned int request);
extern unsigned int near pascal RH_UPDATE_NODE_ADDRESS(HeapNode near *node,
    unsigned char mode);
extern unsigned int near pascal NEW_ITEM_PAGE(void);
#include "RHHOOK.H"
#include "HEAPNODE.H"
extern unsigned char far SWAP_GROW_FILE_ALLOWED;
extern unsigned char far SWAP_EXCHANGE_ALLOWED;
extern unsigned int near pascal RH_PREPARE_DESCRIPTORS(void);
extern void near pascal DISCARD_SWAP_BANK(unsigned int bank);
extern HeapNode near * near pascal EXTEND_HEAP(unsigned long amount);
extern unsigned int near pascal RH_DOS_DUP(int handle);
extern void near pascal RH_DOS_CLOSE(int handle);
extern int near pascal RH_DOS_CREATE(char far *path,unsigned char attribute);
extern unsigned int near pascal RH_DOS_WRITE(int handle,void far *buffer,
    unsigned int count);
extern unsigned int near pascal RH_DOS_READ(int handle,void far *buffer,
    unsigned int count);
extern unsigned long near pascal RH_DOS_SEEK(int handle,unsigned long offset,
    int whence);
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
    bank=RESOLVE_HANDLE(handle,(unsigned int far *)&node_offset);
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    return ((struct PmOutputNodeView near *)node_offset)->output;
}

/* Protected mode: pinning is not needed (selectors never move), so PIN_SEGMENT
   and UNPIN_SEGMENT are empty stubs; PIN_SEGMENT reports success. */
unsigned int far pascal _loadds PIN_SEGMENT(unsigned int segment)
{
    return 0;
}

void far pascal _loadds UNPIN_SEGMENT(unsigned int segment)
{
}

/* Bank 0's find_free_node: find a free node of at least size bytes (32-bit in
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
extern unsigned int PM_TEMP_SEL_A;          /* program DS:070E */
extern unsigned int PM_TEMP_SEL_B;          /* program DS:0710 */
extern void far *PM_LDT_POINTER;            /* program DS:0712, LDT selector at 0714 */
extern unsigned int PM_SEL_FREE_LIST;       /* program DS:60BC: first free LDT slot */
extern unsigned int PM_FREE_SELECTORS;      /* program DS:60C0 */

/* Round a request in bytes up to the active bank's unit (round_mask holds unit-1,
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

/* Toggle bit 8 of the flag byte at +9 in bank 1's record (if bank 1 is set up). */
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
   limit is request_size-1 (FFFFh when request_size is FFFFh); a node with no size gets
   limit 0 and access F7h, others FFh.  A handle below 1000h is a raw index,
   turned into a selector first. */
void near pascal PM_SET_NODE_LIMIT(HeapNode near *node)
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
void near pascal PM_SET_BASE(void)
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
void near pascal PM_TEMP_SELECTOR_A(void)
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

/* As PM_TEMP_SELECTOR_A, for the second temporary selector. */
void near pascal PM_TEMP_SELECTOR_B(void)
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
   node's block: base = the node's key, limit request_size-1, access F2h (data), or
   FAh (code) when the node has flag NODE_KEEP_COPY.  Returns the selector (slot | 7). */
unsigned int near pascal PM_ALLOC_SELECTOR(HeapNode near *node)
{
    asm push ds;
    asm mov ds,word ptr DGROUP:ACTIVE_HEAP.program_segment;
    asm mov bx,word ptr DGROUP:PM_SEL_FREE_LIST;
    asm or bx,bx;
    asm jne slot_ok;
    asm int 3;
    asm int 0;
slot_ok:
    asm dec word ptr DGROUP:PM_FREE_SELECTORS;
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
void near pascal PM_FREE_SELECTOR(unsigned int selector)
{
    asm mov bx,selector;
    asm cmp bx,1000h;
    asm jae free_sel;
    asm shl bx,3;
    asm add bx,1007h;
free_sel:
    asm push ds;
    asm mov ds,word ptr DGROUP:ACTIVE_HEAP.program_segment;
    asm inc word ptr DGROUP:PM_FREE_SELECTORS;
    asm mov es,word ptr DGROUP:PM_LDT_POINTER+2;
    asm and bx,0FFF8h;
    asm mov ax,word ptr DGROUP:PM_SEL_FREE_LIST;
    asm mov es:[bx+2],ax;
    asm mov word ptr DGROUP:PM_SEL_FREE_LIST,bx;
    asm pop ds;
}

/* Block moves installed as the heap's move hooks (INIT_MAIN_HEAP): copy the
   node's request_size bytes from its selector to target (a 32-bit linear base),
   forwards.  On a 386 INIT_MAIN_HEAP patches the jmp at move_up_386 (and
   move_down_386, copy_386, copyback_386) to two nops, so the copy runs in
   dwords.  Protected mode: the source selector is the one named by the
   node's handle (or a temporary selector on the node's key when the node is
   tagged, flag NODE_TAGGED), the target is reached through a temporary selector,
   and afterwards the node's key becomes target, the base of its own
   selector is moved there, and, for the descriptor block in bank 0, the five
   other banks' record selectors are rebased 50h apart. */
void near pascal MOVE_BLOCK_LOWER(HeapNode near *node,unsigned long target)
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
    asm call PM_TEMP_SELECTOR_B;
    asm mov ds,ax;
    asm jmp short up_src;
up_own:
    asm mov ds,es:[si];
up_src:
    asm jcxz up_done;
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call PM_TEMP_SELECTOR_A;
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
    asm call PM_SET_BASE;
    asm pop ds;
    asm mov di,node;
    asm mov [di],ax;
    asm mov [di+2],dx;
    asm cmp byte ptr DGROUP:ACTIVE_HEAP.bank_number,1;
    asm je up_end;
    asm mov bx,node;
    asm cmp bx,word ptr DGROUP:ACTIVE_HEAP.descriptor_block;
    asm jne up_end;
    asm mov cx,5;
    asm mov bx,ds;
up_bank:
    asm add bx,8;
    asm add ax,50h;
    asm adc dl,0;
    asm push cx;
    asm call PM_SET_BASE;
    asm pop cx;
    asm loop up_bank;
up_end: ;
}

/* Bank 0's move_node_higher: as MOVE_BLOCK_LOWER, copying from the last byte
   down (std), for a move to a higher address that may overlap. */
void near pascal MOVE_BLOCK_HIGHER(HeapNode near *node,unsigned long target)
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
    asm call PM_TEMP_SELECTOR_B;
    asm mov ds,ax;
    asm jmp short down_src;
down_own:
    asm mov ds,es:[si];
down_src:
    asm jcxz down_done;
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call PM_TEMP_SELECTOR_A;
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
    asm call PM_SET_BASE;
    asm pop ds;
    asm mov di,node;
    asm mov [di],ax;
    asm mov [di+2],dx;
    asm cmp byte ptr DGROUP:ACTIVE_HEAP.bank_number,1;
    asm je down_end;
    asm mov bx,node;
    asm cmp bx,word ptr DGROUP:ACTIVE_HEAP.descriptor_block;
    asm jne down_end;
    asm mov cx,5;
    asm mov bx,ds;
down_bank:
    asm add bx,8;
    asm add ax,50h;
    asm adc dl,0;
    asm push cx;
    asm call PM_SET_BASE;
    asm pop cx;
    asm loop down_bank;
down_end: ;
}

/* Bank 0's read_node: copy the block to target without relocating it. */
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
    asm call PM_TEMP_SELECTOR_B;
    asm mov ds,ax;
    asm jmp short copy_src;
copy_own:
    asm mov ds,es:[si];
copy_src:
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call PM_TEMP_SELECTOR_A;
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
    asm call PM_TEMP_SELECTOR_A;
    asm push ax;
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call PM_TEMP_SELECTOR_B;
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

/* Protected mode: more program-DS words and a code-segment word used by the
   set-up (see PM_ALLOC_SELECTOR above). */
extern void far *PM_LDT_ALIAS_POINTER;      /* program DS:0716, alias selector at 0718 */
extern unsigned int HEAP_BANK0_SEGMENT;     /* program DS:06DA */
extern unsigned int PM_SEL_LIMIT;           /* program DS:60BE */
extern unsigned int PM_SEL_FIRST;           /* program DS:60C2 */
extern void near pascal HOOK_IRQ3_VECTOR(void);  /* in another source file; no arguments */
extern unsigned int far CODE_ALIAS_SELECTOR;    /* CODE_2:45A8, writable alias of the code */

/* Heap set-up in protected mode, through the DOS extender (INT 21h, AH=EDh
   and AX=E8xxh..E5xxh services): extent_handle names the memory block for
   bank 0 (CX = its size in 8-byte units; 0 means there is none, 1000h), and
   bank1_handle, when not 0, a second block for bank 1.  The extender gives a
   writable alias of the code and the LDT; on a 386 the four word-copy jmps
   in the block moves are patched to nops as in real mode.  Then: the LDT is
   cleared, the free LDT slots are chained, the six bank records are given
   selectors 50h bytes apart, the descriptor bank (descriptors entries from
   1E0h, 1Ah bytes each) is cleared and chained, INIT_BANK builds bank 0, the
   first allocation becomes the locked descriptor block, the move hooks are
   installed and the first page is made.  Returns 0, 1000h or 1002h. */
unsigned int near pascal INIT_MAIN_HEAP(unsigned int extent_handle,
    unsigned int bank1_handle,int descriptors,unsigned int count)
{
    HeapDescriptor near *entry;
    HeapDescriptor near *end;
    end=(HeapDescriptor near *)(descriptors*sizeof(HeapDescriptor)+0x1e0);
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
    asm mov dx,7000h;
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
    asm mov word ptr DGROUP:PM_FREE_SELECTORS,dx;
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
    asm mov ax,7000h;
    asm mov word ptr DGROUP:PM_LDT_ALIAS_POINTER,ax;
    asm mov word ptr DGROUP:PM_LDT_POINTER,ax;
    asm jmp short ldt_test;
ldt_loop:
    asm les bx,dword ptr DGROUP:PM_LDT_POINTER;
    asm mov word ptr es:[bx],0;
    asm mov byte ptr es:[bx+5],0F2h;
    asm mov word ptr es:[bx+2],0FFFFh;
    asm mov byte ptr es:[bx+4],0FFh;
    asm mov word ptr es:[bx+6],0;
    asm les bx,dword ptr DGROUP:PM_LDT_ALIAS_POINTER;
    asm or word ptr es:[bx],8000h;
    asm add word ptr DGROUP:PM_LDT_POINTER,8;
    asm add word ptr DGROUP:PM_LDT_ALIAS_POINTER,8;
ldt_test:
    asm cmp word ptr DGROUP:PM_LDT_POINTER,8000h;
    asm jb ldt_loop;
    asm mov word ptr DGROUP:PM_LDT_POINTER,0;
    asm mov word ptr DGROUP:PM_LDT_ALIAS_POINTER,0;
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
    asm mov cx,6;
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
    asm add ax,50h;
    asm adc dl,0;
    asm loop bank_records;
    asm mov ax,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS;
    asm mov word ptr DGROUP:HEAP_BANK0_SEGMENT,ax;
    asm mov word ptr DGROUP:HEAP_ACTIVE_SEGMENT,ax;
    asm mov es,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS;
    asm xor di,di;
    asm mov ax,di;
    asm mov cx,end;
    asm shr cx,1;
    asm cld;
    asm rep stosw;
    asm mov ds,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS;
    /* The rep stosw above cleared the six bank records and the descriptor
       entries; chain all entries into the free-descriptor list. */
    ACTIVE_HEAP.descriptor_head=(HeapNode near *)(entry=(HeapDescriptor near *)0x1e0);
    for(;entry<end;entry++) entry->next_free=entry+1;
    entry--;
    entry->next_free=0;
    ACTIVE_HEAP.descriptor_count=descriptors;
    asm call INIT_BANK;
    HOOK_IRQ3_VECTOR();
    ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags|6;
    ACTIVE_HEAP.descriptor_block=(HeapNode near *)(entry=(HeapDescriptor near *)
        HEAP_ALLOC_NODE((unsigned int)end));
    ((struct PmOutputWords near *)entry)->offset=FP_OFF(HEAP_DESCRIPTOR_SEGMENTS);
    asm mov word ptr [bx+14h],DGROUP;
    ((HeapNode near *)entry)->flags|=NODE_LOCKED;
    RH_UPDATE_NODE_ADDRESS((HeapNode near *)entry,0);
    ACTIVE_HEAP.write_node=RH_COPY_BLOCK_BACK;
    ACTIVE_HEAP.read_node=RH_COPY_BLOCK;
    ACTIVE_HEAP.move_node_lower=MOVE_BLOCK_LOWER;
    ACTIVE_HEAP.move_node_higher=MOVE_BLOCK_HIGHER;
    ACTIVE_HEAP.find_free_node=(HeapHook)CONV_FIND_FREE_NODE;
    ACTIVE_HEAP.page_size=count<0x20?0x20:count&0xfffc;
    ACTIVE_HEAP.page_segment=NEW_ITEM_PAGE();
    asm mov ds,word ptr DGROUP:ACTIVE_HEAP.program_segment;
    _BX=bank1_handle;
    asm or bx,bx;
    asm je bank1_end;
    _AH=0xed;
    geninterrupt(0x21);
    asm jcxz bank1_end;
    asm push si;
    asm push bx;
    asm push cx;
    asm push dx;
    asm push 1;
    asm push 3;
    asm call INIT_BANK;
    ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags|6;
    ACTIVE_HEAP.write_node=RH_COPY_BLOCK_BACK;
    ACTIVE_HEAP.read_node=RH_COPY_BLOCK;
    ACTIVE_HEAP.move_node_lower=MOVE_BLOCK_LOWER;
    ACTIVE_HEAP.move_node_higher=MOVE_BLOCK_HIGHER;
    ACTIVE_HEAP.find_free_node=(HeapHook)CONV_FIND_FREE_NODE;
    asm mov ds,word ptr DGROUP:ACTIVE_HEAP.program_segment;
    asm mov ax,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS+2;
    asm mov word ptr DGROUP:HEAP_BANK0_SEGMENT,ax;
    asm mov ds,word ptr DGROUP:HEAP_DESCRIPTOR_SEGMENTS;
    ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags^2;
bank1_end:
    asm pop ds;
    return 0;
init_end: ;
}

/* the selector of the resident code; for BCCX.OVY as the binding tool numbered it (inferred) */
#ifdef BCX
#define PROGRAM_CODE_SEL seg PM_LINK_CODE_ALIAS
#else
#define PROGRAM_CODE_SEL 0x3F
#endif

/* Protected mode: after the memory blocks are set up, this links the code's
   own selector (CS) into a table the extender keeps: it fills the
   records of PROGRAM_CODE_SEL's pair of selectors, copies the base of CS's
   descriptor into the descriptor named by the record, and sets the "present
   in alias" bit (80h) in its access byte.  Does nothing when CS is already PROGRAM_CODE_SEL. */
void near pascal PM_LINK_CODE_ALIAS(void)
{
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    asm mov dx,PROGRAM_CODE_SEL;
    asm mov ax,cs;
    asm cmp ax,dx;
    asm je alias_end;
    asm xor dl,8;
    asm mov es,dx;
    asm mov es,es:[1Eh];
    asm mov di,23h;
    asm mov ax,es:[0Eh];
    asm mov cx,es:[0Ch];
    asm mov es:[10h],ax;
    asm cld;
alias_fill:
    asm stosw;
    asm add di,3;
    asm loop alias_fill;
    asm mov es,word ptr DGROUP:PM_LDT_POINTER+2;
    asm mov bx,cs;
    asm and bx,0FFF8h;
    asm mov cx,es:[bx+2];
    asm mov dl,es:[bx+4];
    asm mov bx,ax;
    asm and bx,0FFF8h;
    asm mov es:[bx+2],cx;
    asm mov es:[bx+4],dl;
    asm or byte ptr es:[bx+5],80h;
alias_end:
    asm pop ds;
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

/* Swap-file bank (set up by INIT_SWAP_BANK): ACTIVE_HEAP.page_segment holds
   the file handle and page_size the bank's single big node. */

unsigned int near pascal SWAP_EXTEND_FILE(unsigned long size);
HeapNode near * near pascal SWAP_MAKE_ROOM(unsigned long size);

/* The IDE prepares the swap file in HEAP_ALLOC_NODE (HPALLOC.C) and SWAP_EXTEND_FILE,
   which look at the result; BCCX does it in every swap routine and ignores it. */
#ifdef BCX
#define PREPARE_SWAP_FILE()
#else
#define PREPARE_SWAP_FILE() SWAP_PREPARE_FILE()
#endif

/* Called at the start of every swap-bank operation.  The first time (the
   program-DS counter SWAP_FILE_PREPARED, shared by the swap banks) it grows
   the swap file by 128K.  When that fails the bank is closed and deleted
   (DISCARD_SWAP_BANK) and its HEAP_DESCRIPTOR_SEGMENTS entry cleared, and
   1003h is returned; otherwise 0.  The push/pop ds pairs keep the caller's
   bank DS while the counter is read through the program's DS. */
unsigned int near pascal SWAP_PREPARE_FILE(void)
{
    unsigned int bank;
    bank=ACTIVE_HEAP.bank_number;
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    if(SWAP_FILE_PREPARED==0) {
        ++SWAP_FILE_PREPARED;
        asm pop ds;
        asm push ds;
        if(SWAP_EXTEND_FILE(0x20000UL)) {
            asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
            DISCARD_SWAP_BANK(bank);
            HEAP_DESCRIPTOR_SEGMENTS[bank]=0;
            asm pop ds;
            return 0x1003;
        }
    }
    asm pop ds;
    return 0;
}

/* Grow the active swap bank's file by size bytes: seek to its end and write
   size bytes in pieces of at most 32K taken from whatever memory is at
   linear 40000h (the contents do not matter, only the length; a temporary
   selector reaches it).  Then duplicate and close the handle, which makes
   DOS record the new length.  Returns 0, or 1003h on any error.  The code
   after "ok:" can never run; it is in the original. */
unsigned int near pascal SWAP_EXTEND_FILE(unsigned long size)
{
    unsigned int buffer;
    unsigned int chunk;
#ifdef BCX
    if(SWAP_PREPARE_FILE()) return 0x1003;
#else
    SWAP_PREPARE_FILE();
#endif
    asm mov ax,0;
    asm mov dx,4;
    asm call PM_TEMP_SELECTOR_A;
    asm mov buffer,ax;
    if(RH_DOS_SEEK(ACTIVE_HEAP.page_segment,0UL,2)!=0xFFFFFFFFUL) {
        while(size) {
            if(size>0x8000) chunk=0x8000;
            else chunk=(unsigned int)size;
            if(RH_DOS_WRITE(ACTIVE_HEAP.page_segment,(void far *)((unsigned long)buffer<<16),chunk)!=chunk)
                return 0x1003;
            size-=chunk;
        }
        if(RH_DOS_DUP(ACTIVE_HEAP.page_segment)>0) { RH_DOS_CLOSE(_AX); goto ok; }
    } else return 0x1003;
    return 0x1003;      /* separate returns, as the original: tail-merged */
ok:
    return 0;
    asm pop ds;
    return 0x1003;
}

/* Page a node in from or out to the swap file: seek to the node's key (a
   byte offset in protected mode), then read or write the node's request_size
   bytes at the selector made for target, in two pieces when they exceed
   FFF0h.  An I/O error is reported through the status hook (1, E000h/E001h). */
#define SWAP_TRANSFER(io,code) \
    RH_DOS_SEEK(ACTIVE_HEAP.page_segment,node->key,0); \
    asm mov ax,word ptr target; \
    asm mov dx,word ptr target+2; \
    asm call PM_TEMP_SELECTOR_A; \
    asm push word ptr DGROUP:ACTIVE_HEAP.page_segment; \
    asm push ax; \
    asm mov bx,node; \
    asm mov cx,[bx+0Ch]; \
    asm cmp cx,-16; \
    asm jbe one_piece; \
    asm mov dx,0FFF0h; \
    asm push dx; \
    asm sub cx,dx; \
    asm push cx; \
    asm push word ptr DGROUP:ACTIVE_HEAP.page_segment; \
    asm push ax; \
    asm xor cx,cx; \
    asm push cx; \
    asm push dx; \
    asm call io; \
    asm jae second_piece; \
    asm add sp,8; \
    asm jmp short io_error; \
one_piece: \
    asm xor ax,ax; \
    asm push ax; \
    asm push cx; \
second_piece: \
    asm call io; \
    asm jae done; \
io_error: \
    asm push ds; \
    asm mov ax,1; \
    asm push ax; \
    asm mov ax,code; \
    asm push ax; \
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS; \
    asm call dword ptr DGROUP:HEAP_HOOK_CALLSITE; \
    asm pop ds; \
done: ;

/* Swap bank's read_node: read a node's request_size bytes from the swap file into
   the block at linear address target. */
void near pascal SWAP_READ_NODE(HeapNode near *node,unsigned long target)
{
    PREPARE_SWAP_FILE();
    if(node->request_size) {
        SWAP_TRANSFER(RH_DOS_READ,0E000h)
    }
}

/* Swap bank's write_node: write a node's request_size bytes from the block at linear
   address target to its place in the swap file. */
void near pascal SWAP_WRITE_NODE(HeapNode near *node,unsigned long target)
{
    PREPARE_SWAP_FILE();
    if(node->request_size) {
        SWAP_TRANSFER(RH_DOS_WRITE,0E001h)
    }
}

/* Swap bank's move hook (move_node_lower): read the block from its old place in
   the file into memory at base (the start of bank 0's region), set the new
   key and write it out there. */
void near pascal SWAP_MOVE_NODE(HeapNode near *node,unsigned long key)
{
    unsigned long base;
    PREPARE_SWAP_FILE();
    _ES=ACTIVE_HEAP.program_segment;
    asm mov es,es:[offset DGROUP:HEAP_DESCRIPTOR_SEGMENTS];
    asm mov ax,es:[0];
    asm mov word ptr base,ax;
    asm mov ax,es:[2];
    asm mov word ptr base+2,ax;
    SWAP_READ_NODE(node,base);
    node->key=key;
    SWAP_WRITE_NODE(node,base);
}

/* Swap bank's reclaim hook (find_free_node): free room in the swap bank for
   size bytes, growing the file by 64K when SWAP_GROW_FILE_ALLOWED allows,
   else (SWAP_EXCHANGE_ALLOWED) by compacting the bank: bank 1's region
   start is saved to the bank's reserved node, the bank is compacted through
   SWAP_MOVE_NODE and the saved area is read back.  Protected mode has no
   descriptor-block exchange.  Returns the free node, or 0. */
HeapNode near * near pascal SWAP_MAKE_ROOM(unsigned long size)
{
    HeapNode near *node;
    unsigned long base;
    unsigned long count;
    int bank;
    count=0;
    bank=ACTIVE_HEAP.bank_number;
    PREPARE_SWAP_FILE();
    if(SWAP_GROW_FILE_ALLOWED && !SWAP_EXTEND_FILE(0x10000UL)) {
        node=EXTEND_HEAP(0x10000UL);
        if(node->size>=size) return node;
    }
    if(SWAP_EXCHANGE_ALLOWED==0) return 0;
    if((node=ACTIVE_HEAP.free_head->next_free)==ACTIVE_HEAP.free_head) return 0;
    if(node->next_free==ACTIVE_HEAP.free_head) {
        if(node->size>=size) return node;
        return 0;
    }
    _DS=ACTIVE_HEAP.program_segment;
    if(HEAP_DESCRIPTOR_SEGMENTS[1]==0) return 0;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[1];
    if(ACTIVE_HEAP.leading_fields[1]<0x10000UL) return 0;
    base=ACTIVE_HEAP.leading_fields[0];
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    SWAP_WRITE_NODE((HeapNode near *)ACTIVE_HEAP.page_size,base);
    node=GATHER_FREE_AT_HIGH_END(0xffffffffUL,ACTIVE_HEAP.head,ACTIVE_HEAP.end);
    SWAP_READ_NODE((HeapNode near *)ACTIVE_HEAP.page_size,base);
    return node;
}

/* Swap bank set-up: create the swap file at path, make bank `bank' (a
   selector 8 bytes above the previous bank's) describe it in bytes and
   install the swap hooks.  Does nothing below 128K (20000h). */
/* The swap bank keeps its file's name where other banks keep overlay_size/overlay_reserve. */
struct SwapControl {
    unsigned char preceding_fields[0x38];
    unsigned long path;
};

unsigned int near pascal INIT_SWAP_BANK(int bank,unsigned long size,unsigned long path)
{
    HeapNode near *node;
    int handle;
    if(size<0x20000UL) return 0;
    /* The path is built in DX:AX before the push (as the original does); the
       attribute argument is zeroed through AX, which the original's code also
       does (xor ax,ax; push ax) where a plain 0 would be push 0. */
    _AX=(unsigned int)path;
    _DX=(unsigned int)(path>>16);
    handle=RH_DOS_CREATE((char far *)MK_FP(_DX,_AX),_AX=0);
    if(handle==-1) return 0x1002;
    asm push ds;
    HEAP_DESCRIPTOR_SEGMENTS[bank]=HEAP_DESCRIPTOR_SEGMENTS[0]+bank*8;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[bank];
    ACTIVE_HEAP.page_segment=handle;
    ((struct SwapControl near *)&ACTIVE_HEAP)->path=path;
    asm pop ds;
    asm push ds;
    /* Units are bytes from key 0.  The first node, FFFFh bytes at key 0, is
       fixed low and locked (8008h) with no handle: it reserves room in the
       file for SWAP_MAKE_ROOM's save area, and its node offset is kept in
       page_size (page_segment holds the file handle). */
    INIT_BANK(0UL,size,bank,0x1ff);
    ACTIVE_HEAP.page_size=(unsigned int)(node=HEAP_ALLOC_NODE(0xffff));
    node->flags|=NODE_FIXED_LOW|NODE_LOCKED;
    ((struct PmOutputNodeView near *)node)->output=0;
    ACTIVE_HEAP.head=ACTIVE_HEAP.current=node->next;
    ACTIVE_HEAP.bank_flags=ACTIVE_HEAP.bank_flags|0x80;
    ACTIVE_HEAP.write_node=SWAP_WRITE_NODE;
    ACTIVE_HEAP.read_node=SWAP_READ_NODE;
    ACTIVE_HEAP.move_node_lower=SWAP_MOVE_NODE;
    ACTIVE_HEAP.find_free_node=(HeapHook)SWAP_MAKE_ROOM;
    asm pop ds;
    return 0;
}

/* Far entry: set up swap bank 3 as a 128K file at path, after making sure
   there are spare descriptors.  Returns 0, 1002h when the file cannot be
   created, or 1000h. */
unsigned int far pascal _loadds START_SWAP_BANK(char far *path)
{
    if(RH_PREPARE_DESCRIPTORS()==0) return INIT_SWAP_BANK(3,0x20000UL,(unsigned long)path);
    return 0x1000;
}
