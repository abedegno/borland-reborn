/* target: PM_RHINIT */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far-memory heap: INIT_HEAP, the heap's start-up entry (banks, handle-item pages,
   hooks). Entry points: INIT_HEAP. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: INIT_HEAP is the far entry that INIT_MEMORY_MANAGER (MEMINIT.C)
   calls once at start-up; see HEAPMAIN.C's overview for the heap itself.
   start_seg..end_seg are the paragraphs given to bank 0, count the size of a
   handle-item page, hook the status hook (OUT_OF_MEMORY_HANDLER), and extra,
   when not 0, the path of a swap file for bank 1 (bank 2 in the protected-mode
   build, see below).  60 (3Ch) descriptors are made to begin with in real mode;
   the protected-mode build makes 9C6h.  The detailed notes follow; the routines at 32F0,
   3911, 37C2 and 469F that they mention are now source: INIT_MAIN_HEAP and
   INIT_SWAP_BANK (HEAPMAIN.C), INIT_NULL_BANK (EMSBANK.C), and __OVRINIT,
   which starts the overlay manager. */
/* CODE_2:2CAF..2D67 (no listing; the old linkgroup gap LG003),
   INIT_HEAP: heap start-up.  It clears HEAP_DEFAULT_OWNER_TAG, installs the
   caller's status hook (HEAP_HOOK_CALLSITE), records the CPU type in
   HEAP_CPU_TYPE, then sets up the heap in the paragraphs start_seg..end_seg
   through the CODE_2 routines at 32F0, 3911, 37C2 and 469F (__OVRINIT),
   not yet source.  Returns 0, or 1002h on failure.

   CPU probe (inline asm): 1 = 8086/88, 80186/188 or V20/V30 (push sp
   pushes the new SP), 2 = 286, 3 = 386 or later.  A 286 is told from a 386 by running "mov eax,ebx"
   with the invalid-opcode vector (int 6) pointed at trap; there, "add sp,6"
   drops the interrupt frame.  On a 386 the instruction runs, CPU_TYPE is
   raised again and "sub sp,6" balances the same add.  DS is CS while the
   handler is installed; the 386 path reloads it from cs:HEAP_PROGRAM_DS,
   the 286 path gets it back from the final pop ds.  The vector is restored
   either way.  The store of 1 is in asm: TASM gives it the nop that follows
   at 2CCF (a forward-referenced extern whose size it does not yet know).

   Protected-mode differences (BCCX.OVY):
   - Compiled with -1 (80186 code, so push imm16 and push imm8 as in the target).
   - The descriptor count passed to INIT_MAIN_HEAP is 9C6h, not 3Ch.  Its
     meaning in protected mode has not been traced through INIT_MAIN_HEAP.
   - The swap file (extra) is given to bank 2, not bank 1: the first argument
     of INIT_SWAP_BANK is 2 in the bytes.
   - The probe's last mode directive is "asm .286;" where real mode had
     "asm .8086;".  After .8086 (following .386) BCC compiled the code after
     the probe as mov/push pairs instead of push imm.  The directive itself
     adds no bytes. */
#include <dos.h>
#include "RHHOOK.H"
#include "RHOUT.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int near pascal INIT_MAIN_HEAP(unsigned int start_seg,
    unsigned int end_seg,unsigned int descriptors,unsigned int count);
extern void near pascal INIT_NULL_BANK(void);
extern void near pascal DISCARD_SWAP_BANK(unsigned int bank);
extern void near pascal RELEASE_EMS_BANK(void);
extern void far pascal OVR_SHUTDOWN(void);
extern void near pascal INIT_SWAP_BANK(unsigned int bank,unsigned long size,
    void far *area);
extern unsigned int far pascal __OVRINIT(unsigned int start_seg,
    unsigned int end_seg,void far *table);   /* table 0: its default */

unsigned int far pascal _loadds INIT_HEAP(unsigned int start_seg,
    unsigned int end_seg,unsigned int count,HeapHookCallsite hook,void far *extra)
{
    HEAP_DEFAULT_OWNER_TAG=0;
    HEAP_HOOK_CALLSITE=hook;
    asm mov DGROUP:HEAP_CPU_TYPE,1;
    asm push sp;
    asm pop ax;
    asm cmp ax,sp;
    asm jne probed;
    asm inc byte ptr DGROUP:HEAP_CPU_TYPE;
    asm push ds;
    asm mov ax,3506h;
    asm int 21h;
    asm push es;
    asm push bx;
    asm push cs;
    asm pop ds;
    asm mov dx,offset trap;
    asm mov ax,2506h;
    asm int 21h;
    asm pushf;
    asm .386;               /* for the probe instruction only */
    asm mov eax,ebx;
    asm .286;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    asm inc byte ptr DGROUP:HEAP_CPU_TYPE;
    asm sub sp,6;
    asm trap label near;
    asm add sp,6;
    asm popf;
    asm pop dx;
    asm pop ds;
    asm mov ax,2506h;
    asm int 21h;
    asm pop ds;
probed:
    HEAP_STATUS=0x1002;
    if(INIT_MAIN_HEAP(start_seg,end_seg,0x9c6,count)) return 0x1002;  /* 3Ch in real mode */
    INIT_NULL_BANK();
    if(extra) INIT_SWAP_BANK(2,0x20000UL,extra);                      /* bank 1 in real mode */
    if(__OVRINIT(start_seg,end_seg,(void far *)0)) return 0x1002;
    return 0;
}

/* Protected mode only: the start-up's counterpart at exit, after HPSHUTDN.C's
   SHUTDOWN_HEAP_BANKS in real mode.  The bank records sit at DS:06E2 (bank 2, the swap
   file), DS:06E4 (bank 3) and DS:06E6 (bank 4, released through RELEASE_EMS_BANK).  The
   protected-mode build numbers the swap banks 2 and 3 (INIT_HEAP gives the swap file to
   bank 2).  The far call to OVR_SHUTDOWN and the call to HOOK_IRQ3_VECTOR are in the
   image; neither is recovered yet, so they are declared here by their real-mode names. */
extern unsigned int HEAP_SEGMENT_6E2;   /* program DS:06E2 */
extern unsigned int HEAP_SEGMENT_6E4;   /* program DS:06E4 */
extern unsigned int HEAP_SEGMENT_6E6;   /* program DS:06E6 */
extern void near pascal HOOK_IRQ3_VECTOR(void);

static void far pascal _loadds SHUTDOWN_HEAP_BANKS(void)
{
    if(HEAP_SEGMENT_6E2)
        DISCARD_SWAP_BANK(2);
    if(HEAP_SEGMENT_6E4)
        DISCARD_SWAP_BANK(3);
    if(HEAP_SEGMENT_6E6)
        RELEASE_EMS_BANK();
    OVR_SHUTDOWN();
    HOOK_IRQ3_VECTOR();
}
