/* target: PM_EMSBANK */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: the EMS bank; read, write and move nodes and find free space in
   EMS pages, INIT_EMS_BANK, and the empty null bank. Entry points: INIT_DISCARD_BANK,
   RH_SELF_CALL_BEFORE_EMS, EMS_READ_NODE, EMS_WRITE_NODE, EMS_MOVE_NODE,
   EMS_FIND_FREE_NODE, INIT_EMS_BANK. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: bank 3, the EMS bank, and bank 5, the null bank (see HEAPMAIN.C's
   overview for banks, nodes and hooks).  INIT_EMS_EXT_BANKS (BANKINIT.C) calls
   INIT_EMS_BANK when the EMS page limit allows it; INIT_HEAP (RHINIT.C) calls
   INIT_DISCARD_BANK.
   The EMS bank holds blocks moved out of conventional memory.  Its keys are
   byte addresses within the EMS handle's pages (the real-mode file's keys
   are units of unit_size bytes counted from start).  Its record has extra fields (struct EmsControl): the EMS
   handle at +32h, the page-frame segment at +34h, 400h at +36h (the paragraph
   offset of physical page 1) and start at +38h; the asm reads them as
   ACTIVE_HEAP+32h and so on.  Transfers map one 16K logical page at a time
   into the page frame (int 67h AX=4400h) and copy with rep movsw, saving and
   restoring the page map (AH=47h/48h), probably so the overlay manager, which shares
   the frame, finds its own mapping intact.  The handle and frame come from
   the overlay manager (OVR_EMS_HANDLE, OVR_EMS_FRAME_SEG).
   Bank 5 has no memory: it only keeps the descriptors of discarded blocks,
   so its allocate hook (NEW_DISCARDED_NODE) makes a bare node and its move hooks
   do nothing. */
#include <dos.h>
#include "RHHEAP.H"
#include "RHHOOK.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int far OVR_EMS_FRAME_SEG;
extern unsigned int far OVR_EMS_HANDLE;
extern unsigned int far OVR_EMS_PAGE_COUNT;
extern unsigned int near pascal RH_GROW_DESCRIPTORS(unsigned int count);
extern unsigned int far pascal DETECT_EMS(void);
extern unsigned int far pascal ALLOCATE_EMS_PAGES(unsigned int handle,unsigned int first,
    unsigned int pages);
extern void near pascal INIT_BANK(unsigned long first_key,unsigned long size,
    int bank,unsigned int round_mask);
/* Protected mode: EMS calls go through a near routine instead of int 67h
   (AH = function, DX = handle, status in AH as for int 67h); a far pointer
   is turned into a selector by another near routine (DX:AX in, AX out). */
extern void near EMS_CALL(void);
extern void near FAR_TO_SELECTOR(void);
/* Program-segment globals the descriptor loop of INIT_EMS_BANK reads. */
extern unsigned int near DESCRIPTOR_SELECTOR_NEXT;      /* DS:070Eh */
extern unsigned int near DESCRIPTOR_TABLE_ALIAS;        /* DS:0714h: segment of the descriptor table */
extern HeapNode near * near pascal NEW_DISCARDED_NODE(unsigned int request);
extern unsigned int near pascal RELEASE_DISCARDED_NODE(HeapNode near *node);
extern void near pascal DISCARD_BANK_NO_MOVE(HeapNode near *node,unsigned long key);
extern void near pascal DISCARD_BANK_NO_SPACE(long request);
extern HeapNode near * near pascal GATHER_FREE_AT_HIGH_END(unsigned long needed,
    HeapNode near *stop,HeapNode near *start);
/* EMS bank fields (INIT_EMS_BANK). */
struct EmsControl {
    unsigned char preceding_fields[0x34];
    unsigned int unused_page_segment; /* +34h: page_segment's word; set to FFFFh, no reader seen */
    unsigned int handle;        /* +36h: EMS handle */
    unsigned int frame;         /* +38h: selector of the page frame's first window */
    unsigned int frame_size;    /* +3Ah: selector step between windows (8, one descriptor) */
};

/* Bank 5: an empty range (INIT_BANK with size 0) and no-op move hooks. */
unsigned int near pascal INIT_DISCARD_BANK(void)
{
    asm push ds;
    INIT_BANK(0,0,5,0);   /* 32-bit start and size */
    ACTIVE_HEAP.allocate_node=(HeapWordHook)NEW_DISCARDED_NODE;
    ACTIVE_HEAP.release_node=RELEASE_DISCARDED_NODE;
    ACTIVE_HEAP.write_node=DISCARD_BANK_NO_MOVE;
    ACTIVE_HEAP.read_node=DISCARD_BANK_NO_MOVE;
    ACTIVE_HEAP.move_node_lower=DISCARD_BANK_NO_MOVE;
    ACTIVE_HEAP.find_free_node=(HeapHook)DISCARD_BANK_NO_SPACE;
    asm pop ds;
    return 0;
}

/* Calls itself; nothing references it (RH_SELF_CALL_AFTER_EMS_BANK has the same pattern). */
void near pascal RH_SELF_CALL_BEFORE_EMS(void)
{
    RH_SELF_CALL_BEFORE_EMS();
}

/* EMS transfers through the page frame, 16K pages.  3955 copies the
   node's block from EMS to paragraph target, saving and restoring the page
   map (int 67h AH=47h/48h).  3A04 copies from source to EMS through the
   same code: it sets its own to_ems byte and calls ems_copy (3961), whose
   pop ax discards 3A04's return address, so the code finishes in 3955's
   epilogue and returns straight to 3A04's caller (on 3955's own path the
   push ax before it balances that pop).  This needs both frames laid out
   alike (to_ems at bp-1, SI and DI saved); 3A04's mov si,2 / mov di,2 and
   its epilogue are dead code.  3A20 moves a block within EMS to a new key
   (source mapped to pages 1-3, copied from frame+400h) without saving the
   map; 3B23 saves it around its search.  An EMS error goes to the status
   hook (1, E010h). */
void near pascal EMS_READ_NODE(HeapNode near *node,void far *target)
{
    unsigned char to_ems;
    to_ems=0;
    asm push ax;
    asm ems_copy label near;
    asm pop ax;
    asm mov ax,word ptr target;
    asm mov dx,word ptr target+2;
    asm call FAR_TO_SELECTOR;
    asm mov word ptr target,ax;
    asm mov di,node;
    asm mov dx,word ptr DGROUP:ACTIVE_HEAP+36h;
    asm mov ah,47h;
    asm call EMS_CALL;
    asm shl ah,1;
    asm jb ems_error;
    /* Byte address within the handle = key * unit + start; split into the
       logical page (BX) and the word offset in it (SI); DX = words to copy,
       (request_size + 1) / 2.  Each round maps page BX at physical page 0 and
       copies up to the end of that page. */
    asm mov ax,[di];
    asm mov dx,[di+2];
    asm mov bx,4000h;
    asm div bx;
    asm mov bx,ax;
    asm mov si,dx;
    asm shr si,1;
    asm mov dx,[di+0Ch];
    asm add dx,1;
    asm rcr dx,1;
    asm xor di,di;
next_page:
    asm mov cx,2000h;
    asm sub cx,si;
    asm cmp cx,dx;
    asm jb whole;
    asm mov cx,dx;
whole:
    asm sub dx,cx;
    asm push dx;
    asm mov dx,word ptr DGROUP:ACTIVE_HEAP+36h;
    asm mov ax,4400h;
    asm call EMS_CALL;
    asm pop dx;
    asm shl ah,1;
    asm jb restore;
    asm shl si,1;
    asm push ds;
    asm push bx;
    asm mov ax,target;
    asm mov bx,word ptr DGROUP:ACTIVE_HEAP+38h;
    asm cmp byte ptr to_ems,0;
    asm je copy_from;
    asm xchg bx,ax;
    asm xchg si,di;
copy_from:
    asm mov es,ax;
    asm mov ds,bx;
    asm pop bx;
    asm cld;
    asm rep movsw;
    asm pop ds;
    asm inc bx;
    asm cmp byte ptr to_ems,0;
    asm je copied;
    asm xchg si,di;
copied:
    asm xor si,si;
    asm or dx,dx;
    asm jne next_page;
    asm clc;
restore:
    asm pushf;
    asm mov dx,word ptr DGROUP:ACTIVE_HEAP+36h;
    asm mov ah,48h;
    asm call EMS_CALL;
    asm popf;
    asm jae done;
ems_error:
    asm push ds;
    asm mov ax,1;
    asm push ax;
    asm mov ax,0E010h;
    asm push ax;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    asm call dword ptr DGROUP:HEAP_HOOK_CALLSITE;
    asm pop ds;
done: ;
}

/* The EMS bank's write_node: copy a block from paragraph source into EMS at
   the node's key, through EMS_READ_NODE's code (see above). */
void near pascal EMS_WRITE_NODE(HeapNode near *node,void far *source)
{
    unsigned char to_ems;
    to_ems=1;
    asm mov si,2;
    asm mov di,2;
    asm call ems_copy;
}

/* The EMS bank's move_node_lower: move a block within EMS to key (see above). */
void near pascal EMS_MOVE_NODE(HeapNode near *node,unsigned long key)
{
    unsigned int remaining;
    /* Destination page and word offset are pushed for the copy loop.  Each
       round maps up to three source pages at physical pages 1 to 3 (AX =
       4401h, 4402h, 4403h), advances node->key past the part mapped, then
       copies it from frame+400h into destination pages mapped one at a
       time at physical page 0.  The page map is not saved here (callers
       such as EMS_FIND_FREE_NODE save it).  node->key is set to key at the
       end. */
    remaining=node->request_size;
    asm mov ax,word ptr key;
    asm mov dx,word ptr key+2;
    asm mov bx,4000h;
    asm div bx;
    asm push ax;
    asm shr dx,1;
    asm push dx;
move_again:
    asm mov si,node;
    asm mov ax,[si];
    asm mov dx,[si+2];
    asm mov bx,4000h;
    asm div bx;
    asm mov bx,ax;
    asm push dx;
    asm mov di,dx;
    asm shr di,1;
    asm mov dx,remaining;
    asm add dx,1;
    asm rcr dx,1;
    asm mov ax,4401h;
    asm xor si,si;
map_source:
    asm push ax;
    asm push dx;
    asm mov dx,word ptr DGROUP:ACTIVE_HEAP+36h;
    asm call EMS_CALL;
    asm pop dx;
    asm shl ah,1;
    asm jb move_error;
    asm mov cx,2000h;
    asm sub cx,di;
    asm cmp cx,dx;
    asm jb source_page;
    asm mov cx,dx;
source_page:
    asm add si,cx;
    asm inc bx;
    asm xor di,di;
    asm sub dx,cx;
    asm pop ax;
    asm je mapped;
    asm inc al;
    asm cmp al,4;
    asm jb map_source;
mapped:
    asm shl dx,1;
    asm mov remaining,dx;
    asm mov dx,si;
    asm shl si,1;
    asm mov ax,si;
    asm mov si,node;
    asm add [si],ax;
    asm adc word ptr [si+2],0;
    asm pop si;
    asm pop di;
    asm pop bx;
move_page:
    asm mov cx,2000h;
    asm sub cx,di;
    asm cmp cx,dx;
    asm jb target_page;
    asm mov cx,dx;
target_page:
    asm sub dx,cx;
    asm push dx;
    asm mov dx,word ptr DGROUP:ACTIVE_HEAP+36h;
    asm mov ax,4400h;
    asm call EMS_CALL;
    asm pop dx;
    asm shl ah,1;
    asm jb move_error;
    asm shl di,1;
    asm push ds;
    asm mov ax,word ptr DGROUP:ACTIVE_HEAP+38h;
    asm mov es,ax;
    asm add ax,word ptr DGROUP:ACTIVE_HEAP+3Ah;
    asm mov ds,ax;
    asm cld;
    asm rep movsw;
    asm pop ds;
    asm cmp di,4000h;
    asm jne same_page;
    asm inc bx;
    asm xor di,di;
same_page:
    asm or dx,dx;
    asm jne move_page;
    asm cmp remaining,0;
    asm je moved;
    asm push bx;
    asm shr di,1;
    asm push di;
    asm jmp move_again;
move_error:
    asm add sp,8;
    asm push ds;
    asm mov ax,1;
    asm push ax;
    asm mov ax,0E010h;
    asm push ax;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    asm call dword ptr DGROUP:HEAP_HOOK_CALLSITE;
    asm pop ds;
moved:
    node->key=key;
}

/* The EMS bank's find_free_node, as CONV_FIND_FREE_NODE in HEAPMAIN.C: no free node
   gives 0, one free node is returned when big enough, otherwise the bank is
   compacted (GATHER_FREE_AT_HIGH_END), with the page map saved around the
   moves.  An EMS error goes to the status hook (1, E010h). */
HeapNode near * near pascal EMS_FIND_FREE_NODE(unsigned long size)
{
    HeapNode near *node;
    if((node=ACTIVE_HEAP.free_head->next_free)==ACTIVE_HEAP.free_head) return 0;
    if(node->next_free==ACTIVE_HEAP.free_head) {
        if(node->size>=size) return node;
        return 0;
    }
    /* Pseudo-registers, as the real-mode original had them (int 67h AH=47h, save map). */
    _ES=ACTIVE_HEAP.program_segment;
    _DX=((struct EmsControl near *)&ACTIVE_HEAP)->handle;
    _AH=0x47;
    asm call EMS_CALL;
    asm shl ah,1;
    asm jb map_error;
    node=GATHER_FREE_AT_HIGH_END(size,ACTIVE_HEAP.head,ACTIVE_HEAP.end);
    asm mov dx,word ptr DGROUP:ACTIVE_HEAP+36h;
    asm mov ah,48h;
    asm call EMS_CALL;
    asm shl ah,1;
    asm jae done;
map_error:
    asm push ds;
    asm mov ax,1;
    asm push ax;
    asm mov ax,0E010h;
    asm push ax;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    asm call dword ptr DGROUP:HEAP_HOOK_CALLSITE;
    asm pop ds;
done:
    return node;
}

/* Set up descriptor bank 3 over EMS.  With handle 0, EMS is detected
   (DETECT_EMS) and pages from first are allocated (ALLOCATE_EMS_PAGES),
   clipped to OVR_EMS_PAGE_COUNT.  With any other handle the argument is not
   stored or checked: the bank uses whatever OVR_EMS_HANDLE already holds.
   At least 4 pages.  The unit is computed as in EXTBANK (smallest power of
   two above size/64K); INIT_BANK gets (0, size/unit, 3, unit-1, unit).
   Returns the bytes used, or 0. */
long far pascal _loadds INIT_EMS_BANK(unsigned int handle,unsigned int first,
    unsigned int pages)
{
    unsigned long start;
    unsigned long size;
    if(handle==0) {
        if(!DETECT_EMS()) return 0;
        if(OVR_EMS_PAGE_COUNT<=first) return 0;
        if(!pages || OVR_EMS_PAGE_COUNT-first<pages) pages=OVR_EMS_PAGE_COUNT-first;
        if(pages<4) return 0;
        if(ALLOCATE_EMS_PAGES(handle,first,pages)) return 0;
    } else if(pages<4) return 0;
    asm mov ax,4000h;
    asm mul first;
    asm mov word ptr start,ax;
    asm mov word ptr start+2,dx;
    asm mov ax,4000h;
    asm mul pages;
    asm mov word ptr size,ax;
    asm mov word ptr size+2,dx;
    asm push word ptr start+2;
    asm push word ptr start;
    asm push dx;
    asm push ax;
    asm mov ax,4;
    asm push ax;
    asm mov ax,1;
    asm push ax;
    asm call INIT_BANK;
    ((struct EmsControl near *)&ACTIVE_HEAP)->handle=OVR_EMS_HANDLE;
    ((struct EmsControl near *)&ACTIVE_HEAP)->frame=OVR_EMS_FRAME_SEG;
    ((struct EmsControl near *)&ACTIVE_HEAP)->unused_page_segment=0xffff;
    ((struct EmsControl near *)&ACTIVE_HEAP)->frame_size=0x400;
    ACTIVE_HEAP.write_node=EMS_WRITE_NODE;
    ACTIVE_HEAP.read_node=EMS_READ_NODE;
    ACTIVE_HEAP.move_node_lower=EMS_MOVE_NODE;
    ACTIVE_HEAP.find_free_node=(HeapHook)EMS_FIND_FREE_NODE;
    /* Four descriptors, one per 16K physical page of the frame: base = the
       frame's linear address, 64K limit, data segment (access F2h), 8 bytes
       apart in the descriptor table; the bank's frame becomes the first
       selector and frame_size the step between them. */
    asm push ds;
    asm pop es;
    asm mov ds,word ptr DGROUP:ACTIVE_HEAP.program_segment;
    asm mov bx,DESCRIPTOR_SELECTOR_NEXT;
    asm add bx,10h;
    asm mov ax,word ptr es:[38h];
    asm mov word ptr es:[38h],bx;
    asm mov word ptr es:[3Ah],8;
    asm and bx,0FFF8h;
    asm mov dx,10h;
    asm mul dx;
    asm mov es,DESCRIPTOR_TABLE_ALIAS;
    asm mov cx,4;
make_selector:
    asm mov es:[bx+2],ax;
    asm mov es:[bx+4],dl;
    asm mov word ptr es:[bx],0FFFFh;
    asm mov byte ptr es:[bx+5],0F2h;
    asm add bx,8;
    asm add ax,4000h;
    asm adc dl,0;
    asm loop make_selector;
    return size;
}
