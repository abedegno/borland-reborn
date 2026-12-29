/* target: TL_RHINIT */
/* opts: -mm -G -O -Z -p -r- -1 -B -zCCODE2 */
/* Role: far-memory heap: INIT_HEAP, the heap's start-up entry (banks, handle-item pages,
   hooks). Entry points: INIT_HEAP. */
/* Overview: INIT_HEAP is the far entry TLINKX calls once at start-up; see
   HEAPMAIN.C's overview for the heap itself.  start_seg..end_seg are the
   region given to bank 0, count the size of a handle-item page, hook the
   status hook, and extra an unused swap-file argument (TLINK's heap has no
   swap bank).  It clears HEAP_DEFAULT_OWNER_TAG, installs the caller's
   status hook (HEAP_HOOK_CALLSITE), records the CPU type in HEAP_CPU_TYPE,
   sets up bank 0 (INIT_MAIN_HEAP) and the null bank (INIT_DISCARD_BANK).
   Returns 0, or 1002h on failure.

   CPU probe (inline asm): 1 = 8086/88, 80186/188 or V20/V30 (push sp
   pushes the new SP), 2 = 286, 3 = 386 or later.  A 286 is told from a 386
   by running "mov eax,ebx" with the invalid-opcode vector (int 6) pointed at
   trap; there, "add sp,6" drops the interrupt frame.  On a 386 the
   instruction runs, CPU_TYPE is raised again and "sub sp,6" balances the
   same add.  The store of 1 is in asm (TASM gives it a nop: a
   forward-referenced extern whose size it does not yet know).

   TLINKX against its two references:
   - TLINK.EXE (real mode): same logic (no swap bank, no __OVRINIT, extra
     only cleared), but TLINKX is compiled with -1 (push imm), the probe's
     last mode directive is .286 as in BCCX (after .8086 BCC would emit
     mov/push pairs), and the descriptor count is A9Dh, not 3Ch.
   - BCCX.OVY (protected mode): same -1 and .286, but BCCX passes 9C6h,
     starts a swap bank and the overlay manager, and has a static
     SHUTDOWN_HEAP_BANKS here; TLINKX has none of these (its
     SHUTDOWN_HEAP_BANKS is in HPSHUTDN.C). */
#include <dos.h>
#include "RHHOOK.H"
#include "RHOUT.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern unsigned int near pascal INIT_MAIN_HEAP(unsigned int start_seg,
    unsigned int end_seg,unsigned int descriptors,unsigned int count);
extern void near pascal INIT_DISCARD_BANK(void);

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
    if(INIT_MAIN_HEAP(start_seg,end_seg,0xa9d,count)) return 0x1002;
    INIT_DISCARD_BANK();
    /* TLINK's heap has no swap bank and no overlays: the swap area is only
       cleared (a leftover of BCC's "if(extra) INIT_SWAP_BANK(...)"). */
    extra=0;
    return 0;
}
